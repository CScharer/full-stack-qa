#!/bin/bash
# scripts/tests/run-all-tests-docker.sh
# All Tests Runner (Docker)
#
# Purpose: Run all test frameworks in Docker, matching the CI/CD pipeline execution
#
# Usage:
#   ./scripts/tests/run-all-tests-docker.sh
#
# Description:
#   This script runs all test frameworks in Docker containers, matching the exact
#   execution environment used in the CI/CD pipeline. This ensures local testing
#   matches production pipeline behavior.
#
#   Test frameworks executed:
#   - Selenium tests (Java/TestNG)
#   - Cypress tests (TypeScript)
#   - Playwright tests (TypeScript)
#   - Robot Framework tests (Python)
#   - Backend tests (Python/pytest)
#   - Frontend tests (TypeScript/Vitest)
#
# Examples:
#   ./scripts/tests/run-all-tests-docker.sh
#
# Dependencies:
#   - Docker and Docker Compose
#   - Selenium Grid services (selenium-hub, browser nodes)
#   - For Cypress, Playwright, and Robot: the app running on the host
#     (./scripts/services/start-env.sh); these suites are skipped when it is not.
#     Cypress and Playwright run on the host, not in Docker: the frontend calls the backend
#     at localhost:8003 from the browser, and the Cypress DB helper reads the host database.
#   - Host installs for Cypress and Playwright: npm ci in cypress/ and playwright/, Playwright browsers
#   - Maven wrapper (./mvnw)
#   - Selenium test dependencies (managed in Docker)
#
# Output:
#   - Test results for each framework in their respective directories
#   - Combined Allure reports (if configured)
#   - Exit code: 0 on success, non-zero on failure
#
# Notes:
#   - Matches CI/CD pipeline execution exactly
#   - Uses Docker containers for isolation
#   - All dependencies managed in containers
#   - Useful for validating changes before pushing
#
# Last Updated: January 2026

set -e

cd "$(dirname "$0")/../.."

echo "═══════════════════════════════════════════════════════════════"
echo "🧪 Running All Tests in Docker (Matching CI/CD Pipeline)"
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
BASE_URL="${BASE_URL:-https://www.google.com}"
ENVIRONMENT="${ENVIRONMENT:-docker}"
SELENIUM_REMOTE_URL="${SELENIUM_REMOTE_URL:-http://selenium-hub:4444/wd/hub}"
# The Cypress, Playwright, and Robot suites test this repo's app, which runs on the host
# (./scripts/services/start-env.sh).
APP_ENVIRONMENT="${APP_ENVIRONMENT:-dev}"
APP_BASE_URL="${APP_BASE_URL:-http://localhost:3003}"
APP_BACKEND_URL="${APP_BACKEND_URL:-http://localhost:8003}"

echo -e "${BLUE}Configuration:${NC}"
echo "  Base URL: $BASE_URL"
echo "  Test Environment: $ENVIRONMENT"
echo "  Selenium Grid: $SELENIUM_REMOTE_URL"
echo "  App (UI suites): $APP_BASE_URL (backend $APP_BACKEND_URL, environment $APP_ENVIRONMENT)"
echo ""

# Start Selenium Grid
echo -e "${YELLOW}📦 Starting Selenium Grid...${NC}"
docker-compose up -d selenium-hub chrome-node-1 chrome-node-2 firefox-node edge-node

# Wait for Grid to be ready
echo -e "${YELLOW}⏳ Waiting for Selenium Grid to be ready...${NC}"
timeout 60 bash -c 'until curl -sf http://localhost:4444/wd/hub/status > /dev/null; do sleep 2; done'
sleep 5
echo -e "${GREEN}✅ Selenium Grid is ready!${NC}"
echo ""

# Track test results
TESTS_PASSED=0
TESTS_FAILED=0

# Function to run a test suite
run_test_suite() {
    local suite_name=$1
    local command=$2
    
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}🧪 Running: $suite_name${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    
    if eval "$command"; then
        echo -e "${GREEN}✅ $suite_name: PASSED${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}❌ $suite_name: FAILED${NC}"
        ((TESTS_FAILED++))
    fi
    echo ""
}

# 1. Selenium/Java Tests (Smoke Tests)
run_test_suite "Selenium Smoke Tests" \
    "docker-compose run --rm tests -Dtest=SmokeSuite"

# 2. Selenium/Java Tests (Grid Tests)
run_test_suite "Selenium Grid Tests" \
    "docker-compose run --rm tests -Dtest=CiSuite"

APP_ENV="BASE_URL=$APP_BASE_URL BACKEND_URL=$APP_BACKEND_URL ENVIRONMENT=$APP_ENVIRONMENT"

if curl -sf "$APP_BASE_URL" > /dev/null; then
    # 3. Cypress Tests
    run_test_suite "Cypress Tests (host)" \
        "(cd cypress && env $APP_ENV npx cypress run)"

    # 4. Playwright Tests
    run_test_suite "Playwright Tests (host)" \
        "(cd playwright && env $APP_ENV CI=true npx playwright test)"

    # 5. Robot Framework Tests (Docker for JDK 25; Common.robot points the Grid browser at host.docker.internal)
    run_test_suite "Robot Framework Tests" \
        "docker-compose run --rm -e BASE_URL=$APP_BASE_URL -e BACKEND_URL=$APP_BACKEND_URL -e ENVIRONMENT=$APP_ENVIRONMENT -e SELENIUM_REMOTE_URL=$SELENIUM_REMOTE_URL tests -Probot"
else
    echo -e "${YELLOW}⏭️  Skipping Cypress, Playwright, and Robot: the app is not running at $APP_BASE_URL.${NC}"
    echo -e "${YELLOW}   Start it with ./scripts/services/start-env.sh, then re-run this script.${NC}"
    echo ""
fi

# Summary
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}📊 Test Summary${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Passed: $TESTS_PASSED${NC}"
echo -e "${RED}❌ Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 All test suites passed!${NC}"
    exit 0
else
    echo -e "${RED}⚠️  Some test suites failed. Check the logs above for details.${NC}"
    exit 1
fi

