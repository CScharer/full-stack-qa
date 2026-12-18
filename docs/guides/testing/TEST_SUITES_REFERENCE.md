# Test Suites Reference

> **Living Document** - This document provides a comprehensive reference of all test suites and their execution configurations across all testing frameworks in the project.

## 📋 Table of Contents

- [Overview](#overview)
- [TestNG Test Suites](#testng-test-suites)
- [Playwright Test Configuration](#playwright-test-configuration)
- [Cypress Test Configuration](#cypress-test-configuration)
- [Robot Framework Configuration](#robot-framework-configuration)
- [Selenide Test Configuration](#selenide-test-configuration)
- [Vibium Test Configuration](#vibium-test-configuration)
- [CI/CD Execution Strategy](#cicd-execution-strategy)
- [Parallel Execution Summary](#parallel-execution-summary)
- [Test Result Reporting](#test-result-reporting)

---

## Overview

This project uses multiple testing frameworks, each with different test suites and execution strategies:

<!-- prettier-ignore-start -->
| Framework | Test Suites | Execution Type | CI/CD Job |
| -- | -- | -- | -- |
| **TestNG** | 8 suite classes | Maven Surefire | Multiple jobs |
| **Playwright** | Integration tests | npm test | `playwright-tests` |
| **Cypress** | E2E tests | npm run cypress:run | `cypress-tests` |
| **Robot Framework** | Acceptance tests | Python robot.run | `robot-tests` |
| **Selenide** | 1 suite | Maven Surefire | `selenide-tests` |
| **Vibium** | Visual regression | npm scripts | `vibium-tests` |
<!-- prettier-ignore-end -->

---

## TestNG Test Suites

TestNG is the primary testing framework, run by Maven Surefire.

### Maven Surefire Configuration

**Location**: `pom.xml` (`maven-surefire-plugin`)

```xml
<configuration>
    <parallel>classes</parallel>
    <threadCount>5</threadCount>
    <perCoreThreadCount>true</perCoreThreadCount>
    <systemPropertyVariables>
        <cucumber.execution.parallel.enabled>true</cucumber.execution.parallel.enabled>
        <cucumber.execution.parallel.config.strategy>fixed</cucumber.execution.parallel.config.strategy>
        <cucumber.execution.parallel.config.fixed.parallelism>5</cucumber.execution.parallel.config.fixed.parallelism>
        <allure.results.directory>${project.build.directory}/allure-results</allure.results.directory>
    </systemPropertyVariables>
</configuration>
```

**Default Behavior**:
- Since Surefire 3.6, one JUnit Platform provider runs everything. TestNG classes run through the TestNG JUnit Platform engine, which Surefire adds automatically.
- Test classes run in parallel (5 threads per core). Methods within one class run one at a time, because most TestNG classes keep their WebDriver in an instance field.
- Cucumber parallel execution enabled (5 workers)
- Allure results come from `allure-jupiter` for every engine. Retries come from `GlobalRetryListener`, registered in `src/test/resources/META-INF/services/org.testng.ITestNGListener`.

**Test discovery**: CI suite jobs must **not** rely on default discovery. `scripts/ci/run-maven-tests.sh` passes `-Dtest=<Name>Suite`, so only the classes that suite selects run, not unrelated `src/test/java/com/cjs/qa` classes. **This pollution has happened before** (including on Dependabot PRs) — see [Surefire Suite Scoping](../infrastructure/SUREFIRE_SUITE_SCOPING.md). Keep running the full FE job matrix; fix Surefire scoping instead of disabling jobs.

### Suite Classes

TestNG suite XML files are not supported since Surefire 3.6. Each suite is a JUnit Platform `@Suite` class in `src/test/java/com/cjs/qa/suites/` that lists its test classes with `@SelectClasses`. Run one locally with:

```bash
./scripts/ci/run-maven-tests.sh dev SmokeSuite 1
# or directly
./mvnw test -Dtest=SmokeSuite
```

<!-- prettier-ignore-start -->
| Suite class | Test classes | CI/CD usage |
| -- | -- | -- |
| `SmokeSuite` | `SmokeTests`, `SecretManagerSmokeTest`, `PageObjectGeneratorBrowserTest` | `smoke-tests` job; `grid-tests` when `test_suite` is `smoke` or `all` |
| `CiSuite` | `SimpleGridTest`, `EnhancedGridTests` | `grid-tests` when `test_suite=ci` |
| `ExtendedSuite` | `DataDrivenTests`, `NegativeTests`, `AdvancedFeaturesTests`, `MobileBrowserTests`, `ResponsiveDesignTests` | `grid-tests` when `test_suite=extended` |
| `GridSuite` | `EnhancedGridTests`, `SimpleGridTest` | Local runs |
| `MobileBrowserSuite` | `MobileBrowserTests` | `mobile-browser-tests` job |
| `ResponsiveSuite` | `ResponsiveDesignTests` | `responsive-design-tests` job |
| `MobileSuite` | `MobileBrowserTests`, `ResponsiveDesignTests` | Local runs |
| `SelenideSuite` | `HomePageTests` | `selenide-tests` job |
| `ApiSuite` | Every class in `com.cjs.qa.junit.tests.api` (`APIContractTests`) | Local runs via `scripts/tests/frameworks/run-api-tests.sh` (no Grid or Docker) |
<!-- prettier-ignore-end -->

Notes:

- **Browser**: Grid tests get their session from `com.cjs.qa.utilities.GridBrowser`, which reads `-Dbrowser` (`chrome` by default, `firefox`, `edge`, or `safari`); the `grid-tests` matrix passes one per job, and `grid-tests-safari` passes `safari`. An unknown name fails the run instead of falling back to Chrome. Safari has no headless mode, and `safaridriver` can refuse a new session right after the previous one quits, so `GridBrowser` retries a Safari session up to 3 times, 3 seconds apart (other browsers try once). Each session logs the browser the Grid actually started (`Grid session: requested firefox, got firefox ...`). `MobileBrowserTests` and `ResponsiveDesignTests` use Chrome mobile emulation, so they are skipped when `-Dbrowser` is not `chrome`; their own jobs run them on Chrome.
- **API**: `ApiSuite` selects a package instead of classes, so new classes in `com.cjs.qa.junit.tests.api` join it automatically. `APIContractTests` is a template whose REST Assured calls are commented out.
- **Secret Manager**: `SecretManagerSmokeTest` needs Google Cloud credentials. Without them (as in CI) its tests are reported as skipped.
- **External sites**: `SmokeTests`, `SimpleGridTest`, `EnhancedGridTests`, `DataDrivenTests`, `NegativeTests` and `PageObjectGeneratorBrowserTest` load public sites (Google, GitHub, Wikipedia, and others), so they depend on those sites being reachable.

---

## Playwright Test Configuration

**Location**: `playwright/playwright.config.ts`

**Configuration**:
```typescript
{
  fullyParallel: true,
  retries: 1,
  workers: 1,  // Sequential everywhere: integration specs create data that wizard.spec.ts counts
  projects: process.env.CI ? [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } }
  ] : [
    { name: 'chromium', ... },
    { name: 'firefox', ... },
    { name: 'webkit', ... }
  ]
}
```

**Test Directory**: `playwright/tests/`

**Execution**:
- **Local**: `npm test` (parallel, all browsers)
- **CI**: `npm test` (sequential, chromium only)

**CI/CD Usage**: 
- Job: `playwright-tests`
- Timeout: 10 minutes
- Command: `npm test` (from `playwright/` directory)

**Parallel Execution**:
- ✅ **Local**: Fully parallel (`fullyParallel: true`, `workers: undefined`)
- ❌ **CI**: Sequential (`workers: 1`)

---

## Cypress Test Configuration

**Location**: `cypress/cypress.config.ts`

**Configuration**:
```typescript
{
  e2e: {
    baseUrl: process.env.BASE_URL || 'http://localhost:3003',
    retries: {
      runMode: 1,  // Retry once in CI
      openMode: 0  // No retry in interactive mode
    }
  }
}
```

**Test Directory**: `cypress/cypress/e2e/`

**Execution**:
- **Local**: `npm run cypress:run` or `npm run cypress:open`
- **CI**: `xvfb-run -a npm run cypress:run`

**CI/CD Usage**: 
- Job: `cypress-tests`
- Timeout: 10 minutes
- Command: `xvfb-run -a npm run cypress:run` (from `cypress/` directory)

**Parallel Execution**:
- ❌ **Not configured** - Cypress runs tests sequentially by default
- To enable parallel execution, requires Cypress Dashboard or custom configuration

---

## Robot Framework Configuration

**Location**: `src/test/robot/` (test files)

**Execution**:
- **Command**: `python3 -m robot.run`
- **Output**: `target/robot-reports/`
- **Retry**: Manual retry logic in CI/CD (runs twice if first fails)

**CI/CD Usage**: 
- Job: `robot-tests`
- **Status**: ✅ **Enabled by default** (`enable_robot_tests: default: true`)
- Timeout: 5 minutes (configurable via `robot_tests_timeout_minutes` input)
- Command: `python3 -m robot.run --outputdir target/robot-reports src/test/robot/`
- **Docker Networking**: Uses `172.17.0.1` (Docker bridge gateway) in GitHub Actions to access services

**Parallel Execution**:
- ❌ **Not configured** - Robot Framework runs tests sequentially
- To enable parallel execution, requires `pabot` (Parallel Robot Framework)

---

## Selenide Test Configuration

**Location**: Suite class `com.cjs.qa.suites.SelenideSuite`

**Test Classes**: `com.cjs.qa.junit.tests.HomePageTests`

**Execution**: Via Maven Surefire (same as other TestNG suites)

**CI/CD Usage**: 
- Job: `selenide-tests`
- Timeout: 15 minutes
- Command: `./scripts/ci/run-maven-tests.sh <env> SelenideSuite`

**Parallel Execution**:
- One class, so its methods run one at a time

---

## Vibium Test Configuration

**Location**: `vibium/` directory

**Execution**:
- **Script**: `scripts/run-vibium-tests.sh`
- **Framework**: Visual regression testing

**CI/CD Usage**: 
- Job: `vibium-tests`
- Timeout: 10 minutes
- Command: `./scripts/run-vibium-tests.sh`

**Parallel Execution**:
- ❓ **Unknown** - Depends on Vibium framework configuration

---

## CI/CD Execution Strategy

### Workflow: `.github/workflows/env-fe.yml`

All test jobs run in **parallel** (no dependencies between them):

### Dynamic Configuration Inputs

> **Status**: ✅ **Implemented** - Workflow inputs for timeout, version, and test configuration allow dynamic configuration without modifying workflow files.

**Implemented Inputs**:

**Version Configuration Inputs**:
- `java_version` (default: `'21'`) ✅ - Java version for JDK setup
- `python_version` (default: `'3.11'`) ✅ - Python version for setup-python
- `node_version` (default: `'20'`) ✅ - Node.js version for setup-node

**Test Configuration Inputs**:
- `test_retry_count` (default: `1`) ✅ - Number of retries for failed tests

**Timeout Inputs - Service/Grid Waits**:
- `grid_wait_timeout_seconds` (default: `60`) ✅ - Timeout in seconds for waiting for Selenium Grid
- `service_wait_timeout_seconds` (default: `30`) ✅ - Timeout in seconds for waiting for services (frontend/backend)

**Resource Configuration Inputs**:
- `maven_memory` (default: `'2048m'`) ✅ - Maven heap size (e.g., `2048m`, `4096m`)
- `allure_version` (default: `'3.33.0'`) ✅ - Allure3 CLI version
- `docker_shm_size` (default: `'2gb'`) ✅ - Docker shared memory size for Selenium nodes (e.g., `2gb`, `4gb`)

**Timeout Inputs - Test Execution** (for each test type):
> **Standard**: All timeout defaults are **5 minutes** for consistency. Tests should be optimized to complete within this timeframe.

- `smoke_tests_timeout_minutes` (default: 5 minutes) ✅
- `grid_tests_timeout_minutes` (default: 5 minutes) ✅
- `mobile_tests_timeout_minutes` (default: 5 minutes) ✅
- `responsive_tests_timeout_minutes` (default: 5 minutes) ✅
- `cypress_tests_timeout_minutes` (default: 5 minutes) ✅
- `playwright_tests_timeout_minutes` (default: 5 minutes) ✅
- `robot_tests_timeout_minutes` (default: 5 minutes) ✅
- `selenide_tests_timeout_minutes` (default: 5 minutes) ✅
- `vibium_tests_timeout_minutes` (default: 5 minutes) ✅

**Legend**:
- ✅ All timeout inputs are implemented and default to 5 minutes
- ✅ Version inputs are implemented and allow flexible version selection
- ✅ Test retry count is configurable via input

**Parallel Execution Inputs** (for TestNG-based tests):
- `smoke_tests_parallel` (default: `none`) - Strategy: `none`, `tests`, `methods`, `classes`
- `smoke_tests_thread_count` (default: 1)
- `grid_tests_parallel` (default: `tests`)
- `grid_tests_thread_count` (default: 4)
- `mobile_tests_parallel` (default: `none`)
- `mobile_tests_thread_count` (default: 1)
- `responsive_tests_parallel` (default: `none`)
- `responsive_tests_thread_count` (default: 1)
- `selenide_tests_parallel` (default: `none`)
- `selenide_tests_thread_count` (default: 1)

**Playwright-Specific Inputs**:
- `playwright_tests_workers` (default: 1) - Number of workers in CI

**Usage Example**:
```yaml
# In calling workflow (ci.yml)
uses: ./.github/workflows/env-fe.yml
with:
  environment: 'test'
  # Version Configuration
  java_version: '21'
  python_version: '3.11'
  node_version: '20'
  # Test Configuration
  test_retry_count: 2
  # Timeout Configuration - Test Execution
  smoke_tests_timeout_minutes: 7
  grid_tests_timeout_minutes: 20
  # Timeout Configuration - Service/Grid Waits
  grid_wait_timeout_seconds: 90
  service_wait_timeout_seconds: 45
  # Resource Configuration
  maven_memory: '4096m'
  allure_version: '3.33.0'  # Allure3 CLI
  docker_shm_size: '4gb'
  # Parallel Configuration (planned)
  smoke_tests_parallel: 'tests'
  smoke_tests_thread_count: 4
  playwright_tests_workers: 4
```

**CI/CD Scripts**:

**Maven Test Script**:
All Maven-based tests (TestNG, Selenide) now use the centralized `scripts/ci/run-maven-tests.sh` script:
- **Location**: `scripts/ci/run-maven-tests.sh`
- **Usage**: `./scripts/ci/run-maven-tests.sh <environment> <suite> [retry-count] [browser] [additional-args...]` (suite is a class such as `SmokeSuite` or a short name such as `smoke`)
- **Benefits**: 
  - Centralized Maven test execution
  - Consistent retry handling
  - Easier maintenance and updates

**Allure Environment Properties Script**:
All Allure environment property creation now uses `scripts/ci/create-allure-env-properties.sh`:
- **Location**: `scripts/ci/create-allure-env-properties.sh`
- **Usage**: `./scripts/ci/create-allure-env-properties.sh <environment> <browser> <hub-port> <base-url> <test-suite> [additional-properties...]`
- **Used in**: Grid Tests, Mobile Browser Tests, Responsive Tests, Selenide Tests
- **Benefits**: 
  - Consistent Allure reporting
  - Centralized property management
  - Support for additional custom properties

**Robot Framework Installation Script**:
Robot Framework installation uses `scripts/ci/install-robot-framework.sh`:
- **Location**: `scripts/ci/install-robot-framework.sh`
- **Usage**: `./scripts/ci/install-robot-framework.sh [python-exe]`
- **Used by**: the `robot-tests` CI job, and `scripts/tests/frameworks/run-api-tests.sh` when Robot Framework is missing locally. It writes `PYTHON_EXE` to `$GITHUB_ENV` only when running in GitHub Actions.
- **Benefits**: 
  - Simplified installation process
  - Automatic verification
  - Consistent setup across environments

**Service Verification Script**:
Service verification uses `scripts/ci/verify-services.sh`:
- **Location**: `scripts/ci/verify-services.sh`
- **Usage**: `./scripts/ci/verify-services.sh <base-url> [timeout-seconds]`
- **Benefits**: 
  - Configurable timeout
  - Clear error messages
  - Reusable across test jobs
  - Uses centralized `port-config.sh` for port configuration (single source of truth)
  - Uses `wait-for-service.sh` utility for consistent waiting behavior

**Service Waiting Utility**:
All service waiting logic uses `scripts/ci/wait-for-service.sh`:
- **Location**: `scripts/ci/wait-for-service.sh`
- **Usage**: `./scripts/ci/wait-for-service.sh <url> <service-name> [timeout-seconds] [check-interval]`
- **Used by**: `start-services-for-ci.sh`, `verify-services.sh`, `wait-for-grid.sh`, `wait-for-services.sh`
- **Benefits**:
  - Consistent waiting behavior across all scripts
  - Configurable timeout and check interval
  - Progress reporting every 10 seconds
  - Clear error messages with attempt counts

**Port Utilities**:
All port-related operations use `scripts/ci/port-utils.sh`:
- **Location**: `scripts/ci/port-utils.sh`
- **Functions**: `is_port_in_use`, `get_port_pid`, `stop_port`, `check_port_status`
- **Used by**: `start-services-for-ci.sh`, `stop-services.sh`, `verify-services.sh`
- **Benefits**:
  - Consistent port checking behavior across all scripts
  - Single place to fix bugs and add features
  - Better error messages and status reporting
  - Reusable functions for port management

**Benefits**:
- ✅ No need to modify workflow files for timeout adjustments
- ✅ Easy to experiment with parallel execution settings
- ✅ Environment-specific configurations possible
- ✅ Can be set per workflow run or via workflow_dispatch inputs

**Test Isolation Requirements**:
- ✅ **All tests must be isolated** - No dependencies on other tests
- ✅ **All tests must run independently** - Can execute in any order
- ✅ **All tests must clean up** - No shared state between test runs
- ✅ **All timeouts default to 5 minutes** - Standardized for consistency

**Tests That Cannot Use Parallel Configuration**:
While all tests can have timeout configured, some have limitations for parallel execution:

1. **Integration Tests (Playwright)**:
   - ✅ Timeout: Can be configured
   - ⚠️ Parallel: Limited - Requires shared services and may share database state
   - **Current**: Runs with `workers: 1` in CI to avoid conflicts

2. **Database-Dependent Tests**:
   - ✅ Timeout: Can be configured
   - ⚠️ Parallel: May need sequential execution if tests modify shared database state
   - **Solution**: Use isolated test databases or proper cleanup

3. **Service-Dependent Tests**:
   - ✅ Timeout: Can be configured
   - ⚠️ Parallel: May conflict if tests require exclusive service access
   - **Solution**: Design tests to share services safely

```
┌─────────────────┐
│  smoke-tests    │
│  grid-tests     │
│  mobile-tests   │
│  responsive     │
│  cypress        │
│  playwright     │
│  robot          │
│  selenide       │
│  vibium         │
└─────────────────┘
        │
        ├─────────────────┐
        ▼                 ▼
┌─────────────────┐  ┌─────────────────┐
│  Allure Report  │  │  Test Summary   │
│  (aggregates)   │  │  (Group 3)      │
└─────────────────┘  └─────────────────┘
```

### Job Configuration Summary

> **Note**: This table shows jobs that run by default in CI/CD. `CiSuite` and `ExtendedSuite` run only in `grid-tests` when the `test_suite` input is `ci` or `extended`. `GridSuite` and `MobileSuite` are for local runs. See [Suite Classes](#suite-classes) above.

<!-- prettier-ignore-start -->
| Job | Framework | Timeout | Parallel in CI? | Parallel Within? | Notes |
| -- | -- | -- | -- | -- | -- |
| `smoke-tests` | TestNG | 5 min ✅ | ✅ Yes | ✅ Yes (per class) | Uses `SmokeSuite` |
| `grid-tests` | TestNG | 5 min 🔧 | ✅ Yes | ✅ Yes (per class) | Uses `SmokeSuite` (or `CiSuite` / `ExtendedSuite` from `test_suite`) |
| `mobile-browser-tests` | TestNG | 5 min 🔧 | ✅ Yes | ❌ No (one class) | Uses `MobileBrowserSuite` |
| `responsive-design-tests` | TestNG | 5 min 🔧 | ✅ Yes | ❌ No (one class) | Uses `ResponsiveSuite` |
| `cypress-tests` | Cypress | 5 min 🔧 | ✅ Yes | ❌ No | Will update to 5 min |
| `playwright-tests` | Playwright | 5 min 🔧 | ✅ Yes | ❌ No (workers: 1) | Will update to 5 min; Limited parallel due to shared services |
| `robot-tests` | Robot Framework | 5 min 🔧 | ✅ Yes | ❌ No | Will update to 5 min |
| `selenide-tests` | Selenide/TestNG | 5 min 🔧 | ✅ Yes | ❌ No (one class) | Uses `SelenideSuite` |
| `vibium-tests` | Vibium | 5 min 🔧 | ✅ Yes | ❓ Unknown | Will update to 5 min |
<!-- prettier-ignore-end -->

**Legend**:
- ✅ Already at standard (5 minutes)
- 🔧 Will be updated to 5 minutes standard

---

## Parallel Execution Summary

### TestNG Suites - Parallel Configuration

Every suite uses the Surefire setting below. Classes in a suite run in parallel; methods within one class run one at a time. See [Suite Classes](#suite-classes) for which suites CI uses.

### Maven Surefire Default

- **Parallel**: `classes` (each class on its own thread)
- **Thread Count**: 5 per core
- **Why not `methods`**: most TestNG classes keep their WebDriver in an instance field. With method-level parallelism, one method's teardown quits the browser while others are still using it.

### Framework-Level Parallel Execution

<!-- prettier-ignore-start -->
| Framework | Local | CI | Configuration |
| -- | -- | -- | -- |
| **TestNG** | ✅ Yes (classes, 5 threads/core) | ✅ Yes (classes) | `pom.xml` |
| **Playwright** | ✅ Yes (fully parallel) | ❌ No (workers: 1) | `playwright.config.ts` |
| **Cypress** | ❌ No | ❌ No | Not configured |
| **Robot Framework** | ❌ No | ❌ No | Not configured |
| **Selenide** | ✅ Yes (via Maven) | ❌ No (one class) | `SelenideSuite` |
| **Vibium** | ❓ Unknown | ❓ Unknown | Framework-dependent |
<!-- prettier-ignore-end -->

---

## Test Result Reporting

### Test Summary Job

**Job Name**: `environment-test-summary`  
**Location**: `.github/workflows/env-fe.yml` (line 1160)

**Purpose**: Provides a comprehensive test result summary for all test frameworks in the GitHub Actions UI.

**Includes**:
- ✅ **All Frontend Tests** (Group 3):
  - **Category A** (Selenium Grid + Maven): Smoke, Grid, Mobile, Responsive, Selenide, Vibium
  - **Category B** (Alternative Frameworks): Cypress, Playwright, Robot Framework

**Result Parsing**:
- **Maven Surefire XML** (`TEST-*.xml`) - For TestNG-based tests
- **Allure JSON** (`*-result.json`) - For Allure-integrated tests
- **Playwright JSON** (`results.json`) - For Playwright tests
- **Cypress JSON** (`mochawesome.json`, `cypress-results.json`) - For Cypress tests
- **Robot Framework XML** (`output.xml`) - For Robot Framework tests

**Output**: 
- Total tests count
- Passed/Failed/Error counts
- Status summary (✅ PASSED / ❌ FAILED / ⚠️ NO TESTS FOUND)

**Dependencies**: Waits for all test jobs to complete (Group 3 - all frontend tests)

### Allure Report Job

**Job Name**: `environment-allure-report`  
**Location**: `.github/workflows/env-fe.yml` (line 1082)

**Purpose**: Generates comprehensive Allure HTML reports for all test frameworks.

**Includes**: All test frameworks (Group 3 - all frontend tests)

**Output**: 
- HTML report with detailed test results
- Screenshots, logs, and attachments
- Test execution timeline
- Environment-specific reports per environment (dev, test, prod)

**Deployment**: 
- Artifacts uploaded for each environment
- Combined report generated in main workflow (`combined-allure-report`)
- GitHub Pages deployment (main branch only)

**Note**: The Allure Report includes all test frameworks, while the Test Summary provides a quick overview in the GitHub Actions UI.

---

## Notes

1. **No suite XML files**: Surefire 3.6+ does not support TestNG suite XML files, so parallelism, listeners and test selection are not set per suite. They come from `pom.xml`, `META-INF/services`, and the suite classes.

2. **CI vs Local**: Playwright runs sequentially in CI (`workers: 1`) but parallel locally (`workers: undefined`).

3. **Timeout Issues**: The smoke test suite takes ~250 seconds (4.17 minutes) with a 5-minute timeout, leaving minimal buffer for cleanup.

4. **Grid Tests Matrix**: The `grid-tests` job uses a matrix strategy to run tests across multiple browsers (chrome, firefox, edge) in parallel. Each job passes `-Dbrowser`, so its tests really run in that browser (the two Chrome-only mobile classes are skipped on the firefox and edge jobs). Safari runs as `grid-tests-safari` in the same `env-fe.yml` stage, on an Intel macOS runner (`macos-15-intel`, since GitHub's arm64 macOS runners are often unavailable), because it needs Apple's `safaridriver` and has no Docker image. That job runs in parallel with the other FE tests and uses `continue-on-error`, so a Safari failure does not fail the environment gate. It starts a Safari-only Grid with `scripts/services/start-safari-node.sh standalone` and runs the same suite one test class at a time (`-Dsurefire.parallel=none`), since Safari allows one session at a time. `PageObjectGeneratorBrowserTest` is skipped there because it always requests Chrome. The environment Allure report and test summary wait for Safari, so `grid-results-safari-<env>` is included with the other Grid results.

5. **Planned: Dynamic Configuration**: Workflow inputs for timeout and parallel execution will be added to `.github/workflows/env-fe.yml` to allow dynamic configuration without modifying workflow files. This will enable:
   - Per-run timeout adjustments
   - Easy experimentation with parallel execution settings
   - Environment-specific configurations
   - Configuration via workflow_dispatch inputs
   - See [Planned: Dynamic Configuration Inputs](#planned-dynamic-configuration-inputs) section above for details

6. **Test Isolation Standard**: All tests are designed to be **isolated and run independently**. Tests should:
   - Have no dependencies on other tests
   - Be executable in any order
   - Clean up after themselves
   - Use isolated test data when possible

7. **Standard Timeout**: All test timeouts default to **5 minutes** for consistency. Tests should be optimized to complete within this timeframe. If a test consistently exceeds 5 minutes, it should be:
   - Optimized for performance
   - Split into smaller tests
   - Or have its timeout increased via workflow input (not hardcoded)

8. **Parallel Execution Limitations**: While all tests can have timeout configured in the workflow, some tests have limitations for parallel execution:
   - **Integration tests** (Playwright) may need sequential execution due to shared services/database
   - **Database-dependent tests** may need sequential execution if they modify shared state
   - **Service-dependent tests** may conflict if they require exclusive access
   - **Solution**: Design tests to be parallel-safe with proper isolation and cleanup

---

## Related Documentation

- [Workflow Test Organization](../infrastructure/WORKFLOW_TEST_ORGANIZATION.md) - Test job grouping and organization in GitHub Actions
- [Pipeline Workflow](../infrastructure/PIPELINE_WORKFLOW.md) - Complete pipeline architecture and job dependencies
- [GitHub Actions](../infrastructure/GITHUB_ACTIONS.md) - CI/CD pipeline overview
- [Test Suites Update Guide](TEST_SUITES_UPDATE_GUIDE.md) - Step-by-step guide for updating test configurations

---

**Last Updated**: 2026-12-18  
**Maintained By**: Development Team  
**Review Frequency**: Quarterly or when test suite configurations change

