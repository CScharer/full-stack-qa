#!/bin/bash
# scripts/reporting/convert-performance-to-allure.sh
# Performance Test Results to Allure Converter
#
# Purpose: Convert performance test results (Gatling, JMeter, Locust) into Allure-compatible format
#
# Usage:
#   ./scripts/reporting/convert-performance-to-allure.sh [ENVIRONMENT]
#
# Parameters:
#   ENVIRONMENT   Environment name for metadata (default: "dev")
#                 Used for Allure report metadata and labeling
#
# Examples:
#   ./scripts/reporting/convert-performance-to-allure.sh                # Dev environment
#   ./scripts/reporting/convert-performance-to-allure.sh test           # Test environment
#   ./scripts/reporting/convert-performance-to-allure.sh prod           # Production environment
#
# Description:
#   This script converts performance test results from multiple tools into Allure format:
#   - Gatling results (from target/gatling/)
#   - JMeter results (from target/jmeter/)
#   - Locust results (from target/locust/)
#
#   Converted results are placed in target/allure-results/ for inclusion in Allure reports.
#
# Dependencies:
#   - Performance test results must exist in target/ directories
#   - Allure metadata utilities (scripts/ci/allure-metadata-utils.sh)
#   - jq (JSON processor) for result parsing
#   - Python 3.x (for some conversion utilities)
#
# Output:
#   - Allure-compatible JSON files in target/allure-results/
#   - Performance metrics included in Allure reports
#   - Exit code: 0 on success, non-zero on failure
#
# Notes:
#   - Integrates performance test results with Allure reporting
#   - Adds environment metadata to results
#   - Supports multiple performance testing tools
#   - Results can be combined with UI/API test results
#
# Last Updated: January 2026

set -e

# Source shared metadata utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../ci/allure-metadata-utils.sh" 2>/dev/null || {
    # Fallback if sourcing fails
    get_verification_metadata_json() {
        local env="$1"
        if [ -z "$env" ] || [ "$env" = "unknown" ] || [ "$env" = "combined" ]; then
            echo "[]"
            return
        fi
        local base_url="${BASE_URL:-unknown}"
        local test_timestamp_iso=$(date -u +"%Y-%m-%dT%H:%M:%S" 2>/dev/null || date +"%Y-%m-%dT%H:%M:%S")
        local ci_run_id="${GITHUB_RUN_ID:-local}"
        local ci_run_number="${GITHUB_RUN_NUMBER:-unknown}"
        cat <<EOF
[
    {
      "name": "Base URL",
      "value": "$base_url"
    },
    {
      "name": "Test Execution Time",
      "value": "$test_timestamp_iso"
    },
    {
      "name": "CI Run ID",
      "value": "$ci_run_id"
    },
    {
      "name": "CI Run Number",
      "value": "$ci_run_number"
    }
]
EOF
    }
}

ALLURE_RESULTS_DIR="${1:-target/allure-results}"
PERFORMANCE_RESULTS_DIR="${2:-target}"

echo "🔄 Converting Performance Test Results to Allure Format..."
echo "   Allure Results: $ALLURE_RESULTS_DIR"
echo "   Performance Results: $PERFORMANCE_RESULTS_DIR"
echo ""

# Ensure Allure results directory exists
mkdir -p "$ALLURE_RESULTS_DIR"

# Cross-platform UUID generation
generate_uuid() {
    if command -v uuidgen &> /dev/null; then
        uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-' | cut -c1-32
    elif command -v python3 &> /dev/null; then
        python3 -c "import uuid; print(uuid.uuid4().hex[:32])"
    else
        # Fallback: use random hex
        cat /dev/urandom | head -c 16 | od -An -tx1 | tr -d ' \n'
    fi
}

# Cross-platform MD5 hash
generate_hash() {
    local input="$1"
    if command -v md5sum &> /dev/null; then
        echo -n "$input" | md5sum | cut -d' ' -f1
    elif command -v md5 &> /dev/null; then
        echo -n "$input" | md5 | cut -d' ' -f1
    elif command -v python3 &> /dev/null; then
        python3 -c "import hashlib; print(hashlib.md5('$input'.encode()).hexdigest())"
    else
        # Fallback: use first 32 chars of input
        echo -n "$input" | head -c 32
    fi
}

# Function to create Allure test result JSON
create_allure_result() {
    local name="$1"
    local status="$2"  # passed, failed, broken, skipped
    local duration="$3"  # milliseconds
    local description="$4"
    local full_name="${5:-$name}"
    local environment="${6:-}"  # Optional environment parameter
    local extra_params="${7:-}"  # Optional comma-separated parameter objects (for example, load-test stats)
    
    local uuid=$(generate_uuid)
    local timestamp=$(date +%s)000
    local history_id=$(generate_hash "$full_name")
    # Each tool gets its own report group, from the name prefix ("Locust: ..." -> "Locust Load Tests")
    local suite="${name%%:*} Load Tests"
    
    # Build labels array
    local labels_json='[
    {
      "name": "suite",
      "value": "'"$suite"'"
    },
    {
      "name": "testClass",
      "value": "Performance"
    },
    {
      "name": "epic",
      "value": "Performance Testing"
    }'
    
    # Add environment label if provided
    if [ -n "$environment" ] && [ "$environment" != "unknown" ] && [ "$environment" != "combined" ]; then
        labels_json="${labels_json},
    {
      \"name\": \"environment\",
      \"value\": \"$environment\"
    }"
    fi
    
    labels_json="${labels_json}
  ]"
    
    # Build parameters array
    local params_json="[]"
    if [ -n "$environment" ] && [ "$environment" != "unknown" ] && [ "$environment" != "combined" ]; then
        # Get verification metadata using shared utility
        local verification_metadata=$(get_verification_metadata_json "$environment")
        
        # Build params JSON with Environment and verification metadata
        params_json="[
    {
      \"name\": \"Environment\",
      \"value\": \"$(echo $environment | tr '[:lower:]' '[:upper:]')\"
    }"
        
        # Append verification metadata (remove outer brackets and add comma)
        if [ "$verification_metadata" != "[]" ]; then
            params_json="${params_json},
$(echo "$verification_metadata" | sed 's/^\[//;s/\]$//')"
        fi
        
        if [ -n "$extra_params" ]; then
            params_json="${params_json},
${extra_params}"
        fi
        
        params_json="${params_json}
  ]"
    elif [ -n "$extra_params" ]; then
        params_json="[
${extra_params}
  ]"
    fi
    
    cat > "$ALLURE_RESULTS_DIR/${uuid}-result.json" <<EOF
{
  "uuid": "${uuid}",
  "historyId": "${history_id}",
  "fullName": "$full_name",
  "labels": ${labels_json},
  "name": "$name",
  "status": "$status",
  "statusDetails": {
    "known": false,
    "muted": false,
    "flaky": false
  },
  "stage": "finished",
  "description": "$description",
  "steps": [],
  "attachments": [],
  "parameters": ${params_json},
  "start": $timestamp,
  "stop": $((timestamp + duration))
}
EOF
}

# Convert Gatling Results
if [ -d "$PERFORMANCE_RESULTS_DIR/gatling" ]; then
    echo "📊 Converting Gatling results..."
    
    # Find all Gatling simulation directories
    find "$PERFORMANCE_RESULTS_DIR/gatling" -maxdepth 1 -type d -name "*simulation*" | while read -r SIMULATION_DIR; do
        if [ -f "$SIMULATION_DIR/index.html" ]; then
            SIMULATION_NAME=$(basename "$SIMULATION_DIR" | sed 's/-[0-9]*$//')
            
            # Check if simulation completed successfully by looking for index.html
            # Gatling generates index.html only on successful completion
            if [ -f "$SIMULATION_DIR/index.html" ]; then
                STATUS="passed"
                
                # Try to extract metrics from HTML report (simplified)
                if grep -q "Global" "$SIMULATION_DIR/index.html" 2>/dev/null; then
                    DESCRIPTION="Gatling Simulation: $SIMULATION_NAME - Completed successfully. View detailed report in $SIMULATION_DIR/index.html"
                else
                    DESCRIPTION="Gatling Simulation: $SIMULATION_NAME - Completed successfully"
                fi
                
                # Estimate duration based on typical Gatling runs
                DURATION=120000  # 2 minutes default
                
        # Get environment from environment variable if set
        ENV_FOR_TEST="${ALLURE_ENVIRONMENT:-}"
        
        create_allure_result \
            "Gatling: $SIMULATION_NAME" \
            "$STATUS" \
            "$DURATION" \
            "$DESCRIPTION" \
            "Performance.Gatling.$SIMULATION_NAME" \
            "$ENV_FOR_TEST"
                
                echo "   ✅ Converted: $SIMULATION_NAME"
            fi
        fi
    done
fi

# Convert JMeter Results
if [ -d "$PERFORMANCE_RESULTS_DIR/jmeter" ]; then
    echo "📊 Converting JMeter results..."
    
    # Check for API test results
    if [ -f "$PERFORMANCE_RESULTS_DIR/jmeter/results/api-results.jtl" ]; then
        # Count samples (skip header if present)
        TOTAL_SAMPLES=$(tail -n +2 "$PERFORMANCE_RESULTS_DIR/jmeter/results/api-results.jtl" 2>/dev/null | wc -l | tr -d ' ')
        if [ -z "$TOTAL_SAMPLES" ] || [ "$TOTAL_SAMPLES" = "0" ]; then
            TOTAL_SAMPLES=$(wc -l < "$PERFORMANCE_RESULTS_DIR/jmeter/results/api-results.jtl" 2>/dev/null | tr -d ' ')
        fi
        
        # Count failed samples (check for false in success column, typically 8th field)
        FAILED_SAMPLES=$(awk -F',' 'NR>1 && $8=="false" {count++} END {print count+0}' "$PERFORMANCE_RESULTS_DIR/jmeter/results/api-results.jtl" 2>/dev/null || echo "0")
        
        if [ "$FAILED_SAMPLES" -gt 0 ]; then
            STATUS="failed"
            DESCRIPTION="JMeter API Performance Test - $FAILED_SAMPLES failed samples out of $TOTAL_SAMPLES total"
        else
            STATUS="passed"
            DESCRIPTION="JMeter API Performance Test - All $TOTAL_SAMPLES samples passed successfully"
        fi
        
        # Get environment from environment variable if set
        ENV_FOR_TEST="${ALLURE_ENVIRONMENT:-}"
        
        create_allure_result \
            "JMeter: API Performance Test" \
            "$STATUS" \
            180000 \
            "$DESCRIPTION" \
            "Performance.JMeter.API" \
            "$ENV_FOR_TEST"
        
        echo "   ✅ Converted: API Performance Test ($TOTAL_SAMPLES samples)"
    fi
    
    # Check for Web test results
    if [ -f "$PERFORMANCE_RESULTS_DIR/jmeter/results/web-results.jtl" ]; then
        TOTAL_SAMPLES=$(tail -n +2 "$PERFORMANCE_RESULTS_DIR/jmeter/results/web-results.jtl" 2>/dev/null | wc -l | tr -d ' ')
        if [ -z "$TOTAL_SAMPLES" ] || [ "$TOTAL_SAMPLES" = "0" ]; then
            TOTAL_SAMPLES=$(wc -l < "$PERFORMANCE_RESULTS_DIR/jmeter/results/web-results.jtl" 2>/dev/null | tr -d ' ')
        fi
        
        FAILED_SAMPLES=$(awk -F',' 'NR>1 && $8=="false" {count++} END {print count+0}' "$PERFORMANCE_RESULTS_DIR/jmeter/results/web-results.jtl" 2>/dev/null || echo "0")
        
        if [ "$FAILED_SAMPLES" -gt 0 ]; then
            STATUS="failed"
            DESCRIPTION="JMeter Web Load Test - $FAILED_SAMPLES failed samples out of $TOTAL_SAMPLES total"
        else
            STATUS="passed"
            DESCRIPTION="JMeter Web Load Test - All $TOTAL_SAMPLES samples passed successfully"
        fi
        
        # Get environment from environment variable if set
        ENV_FOR_TEST="${ALLURE_ENVIRONMENT:-}"
        
        create_allure_result \
            "JMeter: Web Load Test" \
            "$STATUS" \
            180000 \
            "$DESCRIPTION" \
            "Performance.JMeter.Web" \
            "$ENV_FOR_TEST"
        
        echo "   ✅ Converted: Web Load Test ($TOTAL_SAMPLES samples)"
    fi
fi

# Convert one Locust *_stats.csv into a single result, with the "Aggregated" row's stats as parameters.
# Columns: Type,Name,Request Count,Failure Count,Median,Average,Min,Max,Average Content Size,Requests/s,
# Failures/s,50%,66%,75%,80%,90%,95%,...
# Stats change every run, so they are "excluded" to keep them out of the historyId.
convert_locust_stats() {
    local csv_file="$1"
    local test_label="$2"   # for example "Quick Smoke Test"
    local full_name="$3"
    local duration="$4"

    local stats
    stats=$(awk -F',' 'NR>1 && $2=="Aggregated" {gsub(/"/, ""); printf "%d %d %s %.1f %s %.1f %.2f", $3, $4, $5, $6, $17, $8, $10}' "$csv_file")
    if [ -z "$stats" ]; then
        echo "   ⚠️  No Aggregated row in $(basename "$csv_file"); skipping"
        return 0
    fi

    local total failed median average p95 max rps
    read -r total failed median average p95 max rps <<< "$stats"
    echo "   📊 Parsed: TOTAL_REQUESTS=$total, FAILED_REQUESTS=$failed"

    local status="passed"
    local description="Locust ${test_label} - All ${total} requests passed successfully"
    if [ "$failed" -gt 0 ]; then
        status="failed"
        description="Locust ${test_label} - ${failed} failed requests out of ${total} total"
    fi

    local stats_params
    stats_params=$(cat <<EOF
    {"name": "Total Requests", "value": "${total}", "excluded": true},
    {"name": "Failed Requests", "value": "${failed}", "excluded": true},
    {"name": "Requests/s", "value": "${rps}", "excluded": true},
    {"name": "Median Response Time (ms)", "value": "${median}", "excluded": true},
    {"name": "Average Response Time (ms)", "value": "${average}", "excluded": true},
    {"name": "95th Percentile (ms)", "value": "${p95}", "excluded": true},
    {"name": "Max Response Time (ms)", "value": "${max}", "excluded": true}
EOF
)

    create_allure_result \
        "Locust: ${test_label}" \
        "$status" \
        "$duration" \
        "$description" \
        "$full_name" \
        "${ALLURE_ENVIRONMENT:-}" \
        "$stats_params"

    echo "   ✅ Converted: ${test_label} (${total} requests)"
}

# Convert Locust Results
if [ -d "$PERFORMANCE_RESULTS_DIR/locust" ]; then
    echo "📊 Converting Locust results..."
    echo "   Locust directory: $PERFORMANCE_RESULTS_DIR/locust"
    echo "   Files found in locust directory:"
    ls -la "$PERFORMANCE_RESULTS_DIR/locust/" 2>/dev/null | head -15 || echo "   (directory empty or not accessible)"
    echo ""
    
    # Check for API load test results
    if [ -f "$PERFORMANCE_RESULTS_DIR/locust/api-load-stats_stats.csv" ]; then
        echo "   ✅ Found: api-load-stats_stats.csv"
        convert_locust_stats "$PERFORMANCE_RESULTS_DIR/locust/api-load-stats_stats.csv" \
            "API Load Test" "Performance.Locust.API" 120000
    fi
    
    # Check for smoke test results (30 second quick test)
    if [ -f "$PERFORMANCE_RESULTS_DIR/locust/quick-smoke_stats.csv" ]; then
        echo "   ✅ Found: quick-smoke_stats.csv (smoke test)"
        convert_locust_stats "$PERFORMANCE_RESULTS_DIR/locust/quick-smoke_stats.csv" \
            "Quick Smoke Test" "Performance.Locust.QuickSmoke" 30000
    fi
    
    # Check for comprehensive test results
    if [ -f "$PERFORMANCE_RESULTS_DIR/locust/comprehensive-stats_stats.csv" ]; then
        echo "   ✅ Found: comprehensive-stats_stats.csv"
        convert_locust_stats "$PERFORMANCE_RESULTS_DIR/locust/comprehensive-stats_stats.csv" \
            "Comprehensive Load Test" "Performance.Locust.Comprehensive" 180000
    fi
    
    # Check for web load test results
    if [ -f "$PERFORMANCE_RESULTS_DIR/locust/web-load-stats_stats.csv" ]; then
        echo "   ✅ Found: web-load-stats_stats.csv"
        convert_locust_stats "$PERFORMANCE_RESULTS_DIR/locust/web-load-stats_stats.csv" \
            "Web Load Test" "Performance.Locust.Web" 180000
    fi
    
    # If no CSV files were found, show what files exist
    CSV_COUNT=$(find "$PERFORMANCE_RESULTS_DIR/locust" -name "*_stats.csv" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$CSV_COUNT" -eq 0 ]; then
        echo "   ⚠️  No *_stats.csv files found in $PERFORMANCE_RESULTS_DIR/locust/"
        echo "   Available files:"
        find "$PERFORMANCE_RESULTS_DIR/locust" -type f 2>/dev/null | head -10 || echo "   (no files found)"
    fi
fi

echo ""
echo "✅ Performance test results converted to Allure format!"
echo "   Results saved to: $ALLURE_RESULTS_DIR"
echo ""
echo "💡 Next steps:"
echo "   allure serve $ALLURE_RESULTS_DIR"
echo "   or"
echo "   allure generate $ALLURE_RESULTS_DIR -o allure-report"
