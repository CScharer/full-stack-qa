#!/bin/bash
# scripts/tests/run-all-tests-docker.sh
# All Tests Runner (Docker)
#
# Purpose: Run all test frameworks in Docker, matching the CI/CD pipeline execution
#
# Usage:
#   ./scripts/tests/run-all-tests-docker.sh
#   PARALLEL=false ./scripts/tests/run-all-tests-docker.sh   # one suite at a time
#
#   By default two groups run at the same time: Smoke, Grid, and Robot in parallel Docker
#   containers, and Cypress then Playwright on the host.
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
#   - Per-suite logs in target/run-all-tests/<suite>.log (override with LOG_DIR)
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
PARALLEL="${PARALLEL:-true}"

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

# Each suite writes its output to $LOG_DIR/<id>.log and its result to $LOG_DIR/<id>.status
LOG_DIR="${LOG_DIR:-target/run-all-tests}"
rm -rf "$LOG_DIR"
mkdir -p "$LOG_DIR"

SUITE_IDS=()
SUITE_NAMES=()

# Usage: run_test_suite <id> <name> <command>
run_test_suite() {
    local id=$1
    local suite_name=$2
    local command=$3
    local start=$SECONDS

    echo -e "${BLUE}🧪 Started: $suite_name${NC}"
    if eval "$command" > "$LOG_DIR/$id.log" 2>&1; then
        echo "PASSED" > "$LOG_DIR/$id.status"
        echo -e "${GREEN}✅ $suite_name: PASSED ($((SECONDS - start))s)${NC}"
    else
        echo "FAILED" > "$LOG_DIR/$id.status"
        echo -e "${RED}❌ $suite_name: FAILED ($((SECONDS - start))s) - see $LOG_DIR/$id.log${NC}"
    fi
}

# Usage: add_suite <id> <name>; registers the suite for the summary
add_suite() {
    SUITE_IDS+=("$1")
    SUITE_NAMES+=("$2")
}

APP_ENV="BASE_URL=$APP_BASE_URL BACKEND_URL=$APP_BACKEND_URL ENVIRONMENT=$APP_ENVIRONMENT"
APP_RUNNING=false
if curl -sf "$APP_BASE_URL" > /dev/null; then
    APP_RUNNING=true
fi

# Docker group: the Maven suites share the Grid and the maven-cache volume
run_docker_group() {
    run_test_suite smoke "Selenium Smoke Tests" \
        "docker-compose run --rm tests -Dtest=SmokeSuite" &
    run_test_suite grid "Selenium Grid Tests" \
        "docker-compose run --rm tests -Dtest=CiSuite" &
    if [ "$APP_RUNNING" = true ]; then
        # Docker for JDK 25; Common.robot points the Grid browser at host.docker.internal
        run_test_suite robot "Robot Framework Tests" \
            "docker-compose run --rm -e BASE_URL=$APP_BASE_URL -e BACKEND_URL=$APP_BACKEND_URL -e ENVIRONMENT=$APP_ENVIRONMENT -e SELENIUM_REMOTE_URL=$SELENIUM_REMOTE_URL tests -Probot" &
    fi
    wait
}

# Host group: sequential, because Playwright creates and deletes records while the
# Cypress wizard spec verifies that none were created
run_host_group() {
    run_test_suite cypress "Cypress Tests (host)" \
        "(cd cypress && env $APP_ENV npx cypress run)"
    run_test_suite playwright "Playwright Tests (host)" \
        "(cd playwright && env $APP_ENV CI=true npx playwright test)"
}

add_suite smoke "Selenium Smoke Tests"
add_suite grid "Selenium Grid Tests"
if [ "$APP_RUNNING" = true ]; then
    add_suite cypress "Cypress Tests (host)"
    add_suite playwright "Playwright Tests (host)"
    add_suite robot "Robot Framework Tests"
else
    echo -e "${YELLOW}⏭️  Skipping Cypress, Playwright, and Robot: the app is not running at $APP_BASE_URL.${NC}"
    echo -e "${YELLOW}   Start it with ./scripts/services/start-env.sh, then re-run this script.${NC}"
    echo ""
fi

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}🧪 Running suites (parallel: $PARALLEL); logs in $LOG_DIR${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
RUN_START=$SECONDS
if [ "$PARALLEL" = true ]; then
    run_docker_group &
    if [ "$APP_RUNNING" = true ]; then
        run_host_group &
    fi
    wait
else
    run_test_suite smoke "Selenium Smoke Tests" "docker-compose run --rm tests -Dtest=SmokeSuite"
    run_test_suite grid "Selenium Grid Tests" "docker-compose run --rm tests -Dtest=CiSuite"
    if [ "$APP_RUNNING" = true ]; then
        run_host_group
        run_test_suite robot "Robot Framework Tests" \
            "docker-compose run --rm -e BASE_URL=$APP_BASE_URL -e BACKEND_URL=$APP_BACKEND_URL -e ENVIRONMENT=$APP_ENVIRONMENT -e SELENIUM_REMOTE_URL=$SELENIUM_REMOTE_URL tests -Probot"
    fi
fi
echo ""

# Summary
TESTS_PASSED=0
TESTS_FAILED=0
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}📊 Test Summary ($((SECONDS - RUN_START))s)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
for i in "${!SUITE_IDS[@]}"; do
    status=$(cat "$LOG_DIR/${SUITE_IDS[$i]}.status" 2>/dev/null || echo "FAILED")
    if [ "$status" = "PASSED" ]; then
        TESTS_PASSED=$((TESTS_PASSED + 1))
        echo -e "${GREEN}  ✅ ${SUITE_NAMES[$i]}${NC}"
    else
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo -e "${RED}  ❌ ${SUITE_NAMES[$i]} ($LOG_DIR/${SUITE_IDS[$i]}.log)${NC}"
    fi
done
echo ""
echo -e "${GREEN}✅ Passed: $TESTS_PASSED${NC}"
echo -e "${RED}❌ Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 All test suites passed!${NC}"
    exit 0
else
    echo -e "${RED}⚠️  Some test suites failed. Check the logs listed above for details.${NC}"
    exit 1
fi

