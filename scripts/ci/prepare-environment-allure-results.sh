#!/bin/bash
# Prepare Allure Results for Single Environment
# Usage: ./scripts/ci/prepare-environment-allure-results.sh <environment> [test-results-dir] [allure-results-dir]
#
# Arguments:
#   environment        - Environment name (dev, test, prod)
#   test-results-dir   - Directory containing downloaded test results (default: test-results)
#   allure-results-dir - Directory where Allure results will be stored (default: allure-results)
#
# This script:
# 1. Copies Allure result files from test-results to allure-results
# 2. Records the environment, and the browser for grid-results-<browser>-<env> artifacts
# 3. Converts Cypress, Playwright, Robot Framework, and Vibium output to Allure format
# 4. Applies the same names, labels, and retry deduplication as the combined report
# 5. Handles missing directories gracefully
# 6. Reports counts of results and screenshots

set -e

ENVIRONMENT="${1:-}"
TEST_RESULTS_DIR="${2:-test-results}"
ALLURE_RESULTS_DIR="${3:-allure-results}"

if [ -z "$ENVIRONMENT" ]; then
    echo "❌ Error: Environment name is required"
    echo "Usage: $0 <environment> [test-results-dir] [allure-results-dir]"
    exit 1
fi

echo "📊 Merging Allure results for $ENVIRONMENT environment..."
echo "   Test results directory: $TEST_RESULTS_DIR"
echo "   Allure results directory: $ALLURE_RESULTS_DIR"
echo ""

# Create Allure results directory
mkdir -p "$ALLURE_RESULTS_DIR"

# Copy test results from this environment (handle missing directories gracefully)
if [ -d "$TEST_RESULTS_DIR" ]; then
    echo "🔄 Copying Allure result files..."
    
    # Copy result JSON files with environment and browser markers (read by add-environment-labels.sh)
    result_count=0
    while read -r result_file; do
        cp "$result_file" "$ALLURE_RESULTS_DIR/"
        uuid=$(basename "${result_file%-result.json}")
        echo "$ENVIRONMENT" > "$ALLURE_RESULTS_DIR/.env.${uuid}.marker"
        browser=$(echo "$result_file" | sed -nE 's#.*grid-results-(chrome|firefox|edge|safari)-.*#\1#p')
        if [ -n "$browser" ]; then
            echo "$browser" > "$ALLURE_RESULTS_DIR/.browser.${uuid}.marker"
        fi
        result_count=$((result_count + 1))
    done < <(find "$TEST_RESULTS_DIR" -name "*-result.json")
    
    # Copy container JSON files
    container_count=$(find "$TEST_RESULTS_DIR" -name "*-container.json" -exec cp {} "$ALLURE_RESULTS_DIR/" \; 2>&1 | wc -l | tr -d ' ' || echo "0")
    
    # Copy attachment files
    attachment_count=$(find "$TEST_RESULTS_DIR" -name "*-attachment.*" -exec cp {} "$ALLURE_RESULTS_DIR/" \; 2>&1 | wc -l | tr -d ' ' || echo "0")
    
    echo "   ✅ Copied files:"
    echo "      - Result files: $result_count"
    echo "      - Container files: $container_count"
    echo "      - Attachment files: $attachment_count"
else
    echo "⚠️  test-results directory not found, creating empty directory"
    mkdir -p "$TEST_RESULTS_DIR"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Cypress, Playwright, Robot Framework, and Vibium upload raw framework output, not Allure JSON.
# Convert it with the same converters the combined report uses (prepare-combined-allure-results.sh).
# Usage: convert_framework <label> <converter script> <file name to find>
convert_framework() {
    local label="$1" converter="$2" file_name="$3" found
    found=$(find "$TEST_RESULTS_DIR" -name "$file_name" 2>/dev/null | head -1)
    if [ -z "$found" ]; then
        echo "   ⚠️  No $file_name found for $label ($ENVIRONMENT)"
        return 0
    fi
    echo "   🔄 Converting $label results ($ENVIRONMENT) from $found"
    if ! bash "$SCRIPT_DIR/$converter" "$ALLURE_RESULTS_DIR" "$(dirname "$found")" "$ENVIRONMENT"; then
        echo "   ⚠️  $label conversion failed for $ENVIRONMENT (continuing)"
    fi
}

echo ""
echo "🔄 Converting framework results to Allure format..."
convert_framework "Cypress" "convert-cypress-to-allure.sh" "cypress-results.json"
convert_framework "Playwright" "convert-playwright-to-allure.sh" "junit.xml"
convert_framework "Robot Framework" "convert-robot-to-allure.sh" "output.xml"
convert_framework "Vibium" "convert-vibium-to-allure.sh" "vitest-results.json"
echo ""

bash "$SCRIPT_DIR/add-environment-labels.sh" "$ALLURE_RESULTS_DIR" "$TEST_RESULTS_DIR"
bash "$SCRIPT_DIR/deduplicate-testng-retries.sh" "$ALLURE_RESULTS_DIR"

# add-environment-labels.sh writes combined-report properties; this report covers one environment
cat > "$ALLURE_RESULTS_DIR/environment.properties" <<EOF
Environment=$ENVIRONMENT
Report.Type=Environment
Execution.Type=CI/CD
EOF

# Count final results
final_result_count=$(find "$ALLURE_RESULTS_DIR" -name "*-result.json" 2>/dev/null | wc -l | tr -d ' ')
final_screenshot_count=$(find "$ALLURE_RESULTS_DIR" -name "*.png" 2>/dev/null | wc -l | tr -d ' ')

echo ""
echo "✅ Merge complete for $ENVIRONMENT!"
echo "   Results: $final_result_count"
echo "   Screenshots: $final_screenshot_count"
