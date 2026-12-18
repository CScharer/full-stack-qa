#!/bin/bash
# scripts/tests/frameworks/run-api-tests.sh
# API Test Runner
#
# Purpose: Run REST API tests without requiring Selenium Grid or Docker
#
# Usage:
#   ./scripts/tests/frameworks/run-api-tests.sh
#
# Description:
#   This script runs REST API tests using REST Assured and Robot Framework.
#   No browser or Selenium Grid is required, making these tests fast and lightweight.
#   1. Java: ApiSuite (every TestNG class in com.cjs.qa.junit.tests.api), via -Dtest=ApiSuite
#   2. Robot Framework: src/test/robot/APITests.robot. If robotframework or
#      robotframework-requests is missing, ./scripts/ci/install-robot-framework.sh installs it first.
#
# Examples:
#   ./scripts/tests/frameworks/run-api-tests.sh
#
# Dependencies:
#   - Maven wrapper (./mvnw)
#   - Java 25+
#   - REST Assured library (via Maven)
#   - Python 3 with pip (Robot Framework is installed automatically when missing;
#     an externally managed Python such as Homebrew's needs an active virtual environment)
#
# Output:
#   - Java results in target/surefire-reports/ and target/allure-results/
#   - Robot results in target/robot-reports/api/
#   - Exit code: 0 when both the Java and Robot API tests ran and passed, non-zero otherwise
#
# Notes:
#   - Fast execution (no browser startup overhead)
#   - The Robot tests call the public JSONPlaceholder API, so they need internet access
#   - Backend (FastAPI) API tests run in-process with ./scripts/tests/frameworks/run-backend-tests.sh
#
# Last Updated: December 2026

ALLURE_RESULTS_DIR="target/allure-results"
ROBOT_OUTPUT_DIR="target/robot-reports/api"
ROBOT_SUITE="src/test/robot/APITests.robot"

echo "🌐 Running API Tests..."
echo "========================================"

echo "Cleaning previous results..."
rm -rf "$ALLURE_RESULTS_DIR" target/surefire-reports "$ROBOT_OUTPUT_DIR"
mkdir -p "$ALLURE_RESULTS_DIR"

echo ""
echo "📊 Java API tests (ApiSuite)..."
echo ""
./mvnw -ntp test -Dtest=ApiSuite
JAVA_EXIT_CODE=$?

echo ""
echo "🤖 Robot Framework API tests ($ROBOT_SUITE)..."
echo ""
if ! python3 -c "import robot, RequestsLibrary" 2>/dev/null; then
    echo "📦 Robot Framework not found for $(command -v python3); installing..."
    ./scripts/ci/install-robot-framework.sh "$(command -v python3)"
fi
if python3 -c "import robot, RequestsLibrary" 2>/dev/null; then
    python3 -m robot --outputdir "$ROBOT_OUTPUT_DIR" "$ROBOT_SUITE"
    ROBOT_EXIT_CODE=$?
else
    echo "❌ Robot Framework could not be installed for python3, so the Robot API tests did not run."
    echo "   If pip refused (externally managed Python), activate a virtual environment and re-run:"
    echo "   python3 -m venv .venv && source .venv/bin/activate"
    ROBOT_EXIT_CODE=1
fi

echo ""
echo "========================================"
if [ $JAVA_EXIT_CODE -eq 0 ] && [ $ROBOT_EXIT_CODE -eq 0 ]; then
    echo "✅ API Tests PASSED"
    TEST_EXIT_CODE=0
else
    echo "⚠️  API Tests completed with failures (Java exit $JAVA_EXIT_CODE, Robot exit $ROBOT_EXIT_CODE)"
    TEST_EXIT_CODE=1
fi
echo "========================================"

echo ""
echo "📊 Test Results:"
echo "  Surefire Reports: $(find target/surefire-reports -name "TEST-*.xml" 2>/dev/null | wc -l | tr -d ' ') files"
echo "  Allure Results: $(find "$ALLURE_RESULTS_DIR" -name "*-result.json" 2>/dev/null | wc -l | tr -d ' ') tests"
if [ -f "$ROBOT_OUTPUT_DIR/report.html" ]; then
    echo "  Robot Report: $ROBOT_OUTPUT_DIR/report.html"
fi

# Only offer the Allure report when someone is at the terminal.
if [ -t 0 ] && command -v allure &> /dev/null; then
    echo ""
    read -p "Generate Allure report? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Generating Allure report..."
        rm -rf target/allure-report
        allure generate "$ALLURE_RESULTS_DIR" -o target/allure-report
        echo "Opening report..."
        allure open target/allure-report
    fi
elif ! command -v allure &> /dev/null; then
    echo ""
    echo "💡 Tip: Install Allure CLI to generate reports:"
    echo "    brew install allure  (macOS)"
    echo "    npm install -g allure"
fi

exit $TEST_EXIT_CODE
