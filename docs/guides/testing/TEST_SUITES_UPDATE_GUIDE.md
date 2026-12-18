# Test Suites Update Guide

> **Purpose**: This document provides a step-by-step guide for updating test suite configurations, including a legend of all configuration options and their effects.

## 📋 Legend

### Status Icons

<!-- prettier-ignore-start -->
| Icon | Meaning | Description |
| -- | -- | -- |
| ✅ | Enabled/Yes | Feature is enabled or value is set |
| ❌ | Disabled/No | Feature is disabled or not set |
| ⚠️ | Warning | Requires attention or has limitations |
| 🔧 | Configurable | Can be modified |
| 📝 | Documentation | Refer to documentation |
| 🔄 | Override | Can override parent configuration |
| ⏱️ | Time-sensitive | Affects execution time |
| 🚀 | Performance | Affects performance |
<!-- prettier-ignore-end -->

### Configuration Types

<!-- prettier-ignore-start -->
| Type | Description | Location |
| -- | -- | -- |
| **Suite Class** | JUnit Platform `@Suite` class listing the TestNG classes a job runs | `src/test/java/com/cjs/qa/suites/*Suite.java` |
| **Maven Config** | Maven Surefire Plugin configuration | `pom.xml` |
| **Framework Config** | Framework-specific configuration files | Framework directories |
| **CI/CD Config** | GitHub Actions workflow configuration | `.github/workflows/*.yml` |
<!-- prettier-ignore-end -->

### Parallel Execution Levels

<!-- prettier-ignore-start -->
| Level | Description | Scope |
| -- | -- | -- |
| **Job Level** | Multiple test jobs run simultaneously | GitHub Actions |
| **Class Level** | Multiple test classes run simultaneously (current setting) | Maven Surefire |
| **Method Level** | Multiple test methods run simultaneously (not safe for classes with one shared WebDriver) | Maven Surefire |
| **Framework Level** | Framework's internal parallel execution | Playwright, Cypress, etc. |
<!-- prettier-ignore-end -->

---

## 📚 Table of Contents

- [Quick Reference](#quick-reference)
- [TestNG Suite Updates](#testng-suite-updates)
- [Maven Configuration Updates](#maven-configuration-updates)
- [Framework Configuration Updates](#framework-configuration-updates)
- [CI/CD Configuration Updates](#cicd-configuration-updates)
- [Common Update Scenarios](#common-update-scenarios)
- [Validation Checklist](#validation-checklist)

---

## Quick Reference

### Suite Class Annotations

Surefire 3.6+ does not support TestNG suite XML files. Suites are JUnit Platform classes:

<!-- prettier-ignore-start -->
| Annotation | Effect | Example |
| -- | -- | -- |
| `@Suite` | Marks the class as a suite | `@Suite public class SmokeSuite {}` |
| `@SelectClasses` | Test classes the suite runs | `@SelectClasses({SmokeTests.class, SimpleGridTest.class})` |
<!-- prettier-ignore-end -->

### Maven Surefire Configuration

<!-- prettier-ignore-start -->
| Property | Values | Effect | Location |
| -- | -- | -- | -- |
| `<parallel>` | `methods`, `classes`, `suites`, `both`, `all` | Parallel execution level | `pom.xml` |
| `<threadCount>` | Integer | Number of threads | `pom.xml` |
| `<perCoreThreadCount>` | `true`, `false` | Scale threads per CPU core | `pom.xml` |
| `<dataproviderthreadcount>` | Integer | Threads for data providers | `pom.xml` |
<!-- prettier-ignore-end -->

### CI/CD Timeout Settings

> **Standard**: All test timeouts default to **5 minutes** for consistency. Tests should be optimized to complete within this timeframe.

<!-- prettier-ignore-start -->
| Job | Current Timeout | Standard Default | Location |
| -- | -- | -- | -- |
| `smoke-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:168` |
| `grid-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:287` |
| `mobile-browser-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:397` |
| `responsive-design-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:503` |
| `cypress-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:592` |
| `playwright-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:669` |
| `robot-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:836` |
| `selenide-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:968` |
| `vibium-tests` | 5 minutes | 5 minutes ✅ | `.github/workflows/env-fe.yml:1065` |
<!-- prettier-ignore-end -->

**Legend**:
- ✅ All timeouts are now standardized to 5 minutes

### CI/CD Workflow Inputs

> **Status**: ✅ **Partially Implemented** - Version, test retry, and timeout inputs are implemented. Parallel execution inputs are planned.

> **Important**: All tests are designed to be **isolated and run independently**. All timeout defaults are set to **5 minutes** for consistency.

> **⚠️ Infrastructure Constraints**: Pipeline runners, memory, CPU, and other infrastructure resources **cannot be changed**. All test configurations must work within existing resource limits. If tests fail due to resource constraints, solutions must focus on optimization, reducing parallelism, or splitting tests - not increasing resources.

**Implemented Inputs**:

**Version Configuration** (✅ Implemented):
- `java_version` (default: `'21'`) - Java version for JDK setup
- `python_version` (default: `'3.11'`) - Python version for setup-python
- `node_version` (default: `'20'`) - Node.js version for setup-node

**Test Configuration** (✅ Implemented):
- `test_retry_count` (default: `1`) - Number of retries for failed tests

**Timeout Configuration** (✅ Implemented):
- **Test Execution Timeouts**: All timeout inputs default to 5 minutes and are configurable per test type
- **Service/Grid Wait Timeouts**: 
  - `grid_wait_timeout_seconds` (default: 60) - For waiting for Selenium Grid
  - `service_wait_timeout_seconds` (default: 30) - For waiting for frontend/backend services

**Resource Configuration** (✅ Implemented):
- `maven_memory` (default: `'2048m'`) - Maven heap size
- `allure_version` (default: `'3.34.1'`) - Allure3 CLI version
- `docker_shm_size` (default: `'2gb'`) - Docker shared memory for Selenium nodes

**Parallel Execution Configuration** (🔧 Planned):
**New Input Structure** (to be added):

<!-- prettier-ignore-start -->
| Input Name | Type | Default | Description | Example |
| -- | -- | -- | -- | -- |
| `smoke_tests_timeout_minutes` | number | 5 | Timeout in minutes for smoke tests | `7` |
| `smoke_tests_parallel` | string | `none` | Parallel execution strategy for smoke tests | `tests` |
| `smoke_tests_thread_count` | number | 1 | Number of threads for parallel execution | `4` |
| `grid_tests_timeout_minutes` | number | 5 | Timeout in minutes for grid tests | `5` |
| `grid_tests_parallel` | string | `tests` | Parallel execution strategy for grid tests | `methods` |
| `grid_tests_thread_count` | number | 4 | Number of threads for parallel execution | `4` |
| `mobile_tests_timeout_minutes` | number | 5 | Timeout in minutes for mobile tests | `5` |
| `mobile_tests_parallel` | string | `none` | Parallel execution strategy for mobile tests | `tests` |
| `mobile_tests_thread_count` | number | 1 | Number of threads for parallel execution | `2` |
| `responsive_tests_timeout_minutes` | number | 5 | Timeout in minutes for responsive tests | `5` |
| `responsive_tests_parallel` | string | `none` | Parallel execution strategy for responsive tests | `tests` |
| `responsive_tests_thread_count` | number | 1 | Number of threads for parallel execution | `2` |
| `cypress_tests_timeout_minutes` | number | 5 | Timeout in minutes for Cypress tests | `5` |
| `playwright_tests_timeout_minutes` | number | 5 | Timeout in minutes for Playwright tests | `5` |
| `playwright_tests_workers` | number | 1 | Number of workers for Playwright (CI only) | `4` |
| `robot_tests_timeout_minutes` | number | 5 | Timeout in minutes for Robot Framework tests | `5` |
| `selenide_tests_timeout_minutes` | number | 5 | Timeout in minutes for Selenide tests | `5` |
| `selenide_tests_parallel` | string | `none` | Parallel execution strategy for Selenide tests | `tests` |
| `selenide_tests_thread_count` | number | 1 | Number of threads for parallel execution | `4` |
| `vibium_tests_timeout_minutes` | number | 5 | Timeout in minutes for Vibium tests | `5` |
<!-- prettier-ignore-end -->

**⚠️ Tests That Cannot Use Timeout/Parallel Configuration**:

All tests **CAN** have timeout configured in the workflow. However, some tests have limitations for parallel execution:

1. **Integration Tests (Playwright)**: 
   - ✅ **Timeout**: Can be configured
   - ⚠️ **Parallel**: Limited - Requires shared services (backend/frontend) and may share database state
   - **Note**: Runs with `workers: 1` (CI and local) because the integration specs create applications and contacts while `wizard.spec.ts` asserts those counts don't change

2. **Database-Dependent Tests**:
   - ✅ **Timeout**: Can be configured
   - ⚠️ **Parallel**: May need sequential execution if tests modify shared database state
   - **Solution**: Use isolated test databases or proper cleanup between tests

3. **Service-Dependent Tests**:
   - ✅ **Timeout**: Can be configured
   - ⚠️ **Parallel**: May conflict if tests require exclusive access to services
   - **Solution**: Tests should be designed to share services safely

**Best Practice**: All tests should be designed to:
- ✅ Run independently (no dependencies on other tests)
- ✅ Use isolated test data
- ✅ Clean up after themselves
- ✅ Support parallel execution when possible

**Parallel Execution Strategy Values**:
- `none` - Sequential execution (no parallelization)
- `tests` - Run test groups in parallel (recommended for most suites)
- `methods` - Run test methods in parallel (faster but more complex)
- `classes` - Run test classes in parallel

**Usage Example** (in workflow step):
```yaml
- name: Run Smoke Tests
  timeout-minutes: ${{ inputs.smoke_tests_timeout_minutes || 5 }}
  env:
    PARALLEL_STRATEGY: ${{ inputs.smoke_tests_parallel || 'none' }}
    THREAD_COUNT: ${{ inputs.smoke_tests_thread_count || 1 }}
  run: |
    ./scripts/ci/run-maven-tests.sh "${{ inputs.environment }}" SmokeSuite 1 "" \
      "-Dparallel=${{ inputs.smoke_tests_parallel || 'none' }} -DthreadCount=${{ inputs.smoke_tests_thread_count || 1 }}"
```

> **Note**: `pom.xml` sets `<parallel>` and `<threadCount>` explicitly, and explicit plugin configuration wins over `-D` properties. These inputs would need `pom.xml` to read them from properties first.

---

## TestNG Suite Updates

### File Locations

Suite classes live in `src/test/java/com/cjs/qa/suites/`: `SmokeSuite`, `CiSuite`, `ExtendedSuite`, `GridSuite`, `MobileBrowserSuite`, `ResponsiveSuite`, `MobileSuite`, `SelenideSuite`. See [Test Suites Reference](TEST_SUITES_REFERENCE.md#suite-classes) for what each one runs.

Settings that used to sit in each suite XML are now shared:

- **Parallelism**: `pom.xml` Surefire `<parallel>classes</parallel>`. Classes run in parallel; methods within a class run one at a time.
- **Allure**: `allure-jupiter` reports every engine. Don't add `allure-testng`.
- **Retries**: `GlobalRetryListener`, registered in `src/test/resources/META-INF/services/org.testng.ITestNGListener`.

### Step-by-Step: Add a New Test Class

**Scenario**: Add a new test class to the smoke suite

1. **Open the suite class**: `src/test/java/com/cjs/qa/suites/SmokeSuite.java`

2. **Add the class to `@SelectClasses`** (and its import):
   ```java
   @Suite
   @SelectClasses({
     SmokeTests.class,
     SecretManagerSmokeTest.class,
     PageObjectGeneratorBrowserTest.class,
     NewSmokeTest.class
   })
   public class SmokeSuite {}
   ```

3. **If the class keeps its WebDriver in an instance field**, that's fine: methods within one class never run in parallel.

4. **Test locally**:
   ```bash
   ./scripts/ci/run-maven-tests.sh dev SmokeSuite 1
   ```
   Confirm the log shows only the suite's classes.

### Step-by-Step: Create a New Test Suite

**Scenario**: Create a new test suite for regression tests

1. **Create the suite class** `src/test/java/com/cjs/qa/suites/RegressionSuite.java` (the name must end in `Suite`, so a plain `mvn test` doesn't pick it up):
   ```java
   package com.cjs.qa.suites;

   import org.junit.platform.suite.api.SelectClasses;
   import org.junit.platform.suite.api.Suite;

   import com.cjs.qa.junit.tests.RegressionTests;

   /** Regression checks. */
   @Suite
   @SelectClasses(RegressionTests.class)
   public class RegressionSuite {}
   ```

2. **Add CI/CD job** (if needed):
   - Edit `.github/workflows/env-fe.yml`
   - Call `./scripts/ci/run-maven-tests.sh "<env>" RegressionSuite ...` following the existing jobs
   - Set appropriate timeout

3. **Test locally**:
   ```bash
   ./scripts/ci/run-maven-tests.sh dev regression 1
   ```

---

## Maven Configuration Updates

### File Location

`pom.xml` (`maven-surefire-plugin`)

### Step-by-Step: Change Default Parallel Configuration

**Scenario**: Increase default thread count from 5 to 10

1. **Open pom.xml**:
   ```bash
   vim pom.xml
   ```

2. **Locate the maven-surefire-plugin configuration**

3. **Update threadCount**:
   ```xml
   <!-- Before -->
   <threadCount>5</threadCount>
   
   <!-- After -->
   <threadCount>10</threadCount>
   ```

4. **Update Cucumber parallelism** (if using Cucumber):
   ```xml
   <!-- Before -->
   <cucumber.execution.parallel.config.fixed.parallelism>5</cucumber.execution.parallel.config.fixed.parallelism>
   
   <!-- After -->
   <cucumber.execution.parallel.config.fixed.parallelism>10</cucumber.execution.parallel.config.fixed.parallelism>
   ```

5. **Test locally**:
   ```bash
   ./mvnw -ntp test
   ```

6. **Monitor resource usage**:
   - Check CPU and memory usage
   - Ensure tests don't fail due to resource constraints
   - **⚠️ Note**: Pipeline resources cannot be increased - optimize tests to work within existing constraints

### Step-by-Step: Change Parallel Strategy

**Current setting**: `<parallel>classes</parallel>`. It was `methods` until December 2026. That ran a class's methods at the same time against one shared WebDriver field, so one method's teardown quit the browser others were using.

1. **Open pom.xml**

2. **Only switch to `methods`** for classes whose driver is per thread (for example `MobileBrowserTests`, which uses a `ThreadLocal<WebDriver>`). Most classes are not safe for it.

3. **Note**: This affects every suite. Suite XML files used to be able to override it; suite classes can't.

4. **Test locally**:
   ```bash
   ./mvnw -ntp test
   ```

---

## Framework Configuration Updates

### Playwright Configuration

**File**: `playwright/playwright.config.ts`

#### Step-by-Step: Enable Parallel Execution in CI

**Scenario**: Enable parallel execution for Playwright tests in CI

1. **Open playwright.config.ts**

2. **Update workers configuration**:
   ```typescript
   // Before
   workers: 1,
   
   // After
   workers: process.env.CI ? 4 : 1,  // 4 workers in CI
   ```
   Only do this after isolating the data the integration specs create from the counts `wizard.spec.ts` checks; otherwise the wizard tests fail intermittently.

3. **Test in CI**:
   - Push changes
   - Monitor CI/CD pipeline execution time
   - Check for resource constraints

#### Step-by-Step: Add Retry Configuration

**Scenario**: Increase retry count for flaky tests

1. **Open playwright.config.ts**

2. **Update retries**:
   ```typescript
   // Before
   retries: 1,
   
   // After
   retries: 2,  // Retry twice on failure
   ```

3. **Test locally**:
   ```bash
   cd playwright
   npm test
   ```

### Cypress Configuration

**File**: `cypress/cypress.config.ts`

#### Step-by-Step: Enable Parallel Execution

**Scenario**: Enable parallel execution for Cypress tests

1. **Open cypress.config.ts**

2. **Add parallel configuration** (requires Cypress Dashboard or custom setup):
   ```typescript
   export default defineConfig({
     e2e: {
       // ... existing config ...
       // Note: Parallel execution requires Cypress Dashboard or custom configuration
     }
   })
   ```

3. **Alternative**: Use `cypress-parallel` package or similar

**Note**: Cypress doesn't support native parallel execution without additional setup.

---

## CI/CD Configuration Updates

### File Location

`.github/workflows/env-fe.yml`

### Step-by-Step: Using Existing Workflow Inputs

**Scenario**: Configure version, retry count, and timeout for test runs

**Version Inputs** (✅ Already Implemented):
```yaml
# In calling workflow (ci.yml)
uses: ./.github/workflows/env-fe.yml
with:
  environment: 'test'
  java_version: '21'        # Optional: defaults to '21'
  python_version: '3.11'    # Optional: defaults to '3.11'
  node_version: '20'         # Optional: defaults to '20'
  test_retry_count: 2       # Optional: defaults to 1
  smoke_tests_timeout_minutes: 7  # Optional: defaults to 5
  # Resource Configuration
  maven_memory: '4096m'     # Optional: defaults to '2048m'
  allure_version: '3.34.1'  # Optional: defaults to '3.34.1' (Allure3)
  docker_shm_size: '4gb'   # Optional: defaults to '2gb'
```

### Step-by-Step: Add New Workflow Inputs (Parallel Execution - Planned)

**Scenario**: Add parallel execution inputs for all test types

> **Note**: Version, retry, and timeout inputs are already implemented. This section covers adding parallel execution inputs (planned).

1. **Open env-fe.yml**:
   ```bash
   vim .github/workflows/env-fe.yml
   ```

2. **Locate inputs section** (around line 5, after existing `enable_*_tests` inputs)

3. **Add timeout inputs** (already implemented, but shown for reference):
   ```yaml
   # Timeout Configuration - Minutes (all default to 5 minutes)
   smoke_tests_timeout_minutes:
     description: 'Timeout in minutes for Smoke Tests'
     type: number
     default: 5
   grid_tests_timeout_minutes:
     description: 'Timeout in minutes for Grid Tests'
     type: number
     default: 5
   mobile_tests_timeout_minutes:
     description: 'Timeout in minutes for Mobile Browser Tests'
     type: number
     default: 5
   responsive_tests_timeout_minutes:
     description: 'Timeout in minutes for Responsive Design Tests'
     type: number
     default: 5
   cypress_tests_timeout_minutes:
     description: 'Timeout in minutes for Cypress Tests'
     type: number
     default: 5
   playwright_tests_timeout_minutes:
     description: 'Timeout in minutes for Playwright Tests'
     type: number
     default: 5
   robot_tests_timeout_minutes:
     description: 'Timeout in minutes for Robot Framework Tests'
     type: number
     default: 5
   selenide_tests_timeout_minutes:
     description: 'Timeout in minutes for Selenide Tests'
     type: number
     default: 5
   vibium_tests_timeout_minutes:
     description: 'Timeout in minutes for Vibium Tests'
     type: number
     default: 5
   ```

4. **Add parallel execution inputs** (after timeout inputs):
   ```yaml
   # Parallel Execution Configuration - TestNG Suites
   smoke_tests_parallel:
     description: 'Parallel execution strategy for Smoke Tests (none, tests, methods, classes)'
     type: string
     default: 'none'
   smoke_tests_thread_count:
     description: 'Number of threads for Smoke Tests parallel execution'
     type: number
     default: 1
   grid_tests_parallel:
     description: 'Parallel execution strategy for Grid Tests'
     type: string
     default: 'tests'
   grid_tests_thread_count:
     description: 'Number of threads for Grid Tests parallel execution'
     type: number
     default: 3
   mobile_tests_parallel:
     description: 'Parallel execution strategy for Mobile Browser Tests'
     type: string
     default: 'none'
   mobile_tests_thread_count:
     description: 'Number of threads for Mobile Browser Tests parallel execution'
     type: number
     default: 1
   responsive_tests_parallel:
     description: 'Parallel execution strategy for Responsive Design Tests'
     type: string
     default: 'none'
   responsive_tests_thread_count:
     description: 'Number of threads for Responsive Design Tests parallel execution'
     type: number
     default: 1
   selenide_tests_parallel:
     description: 'Parallel execution strategy for Selenide Tests'
     type: string
     default: 'none'
   selenide_tests_thread_count:
     description: 'Number of threads for Selenide Tests parallel execution'
     type: number
     default: 1
   
   # Parallel Execution Configuration - Playwright
   playwright_tests_workers:
     description: 'Number of workers for Playwright Tests (CI only, local uses default)'
     type: number
     default: 1
   ```

5. **Update workflow steps to use inputs**:
   ```yaml
   # Example: Update smoke-tests job (current implementation)
   - name: Run Smoke Tests
     timeout-minutes: ${{ inputs.smoke_tests_timeout_minutes || 5 }}
     run: |
       chmod +x scripts/ci/run-maven-tests.sh
       ./scripts/ci/run-maven-tests.sh \
         "${{ inputs.environment }}" \
         "SmokeSuite" \
         "${{ inputs.test_retry_count || 1 }}"
   
   # Example: With parallel execution (planned)
   - name: Run Smoke Tests
     timeout-minutes: ${{ inputs.smoke_tests_timeout_minutes || 5 }}
     env:
       PARALLEL_STRATEGY: ${{ inputs.smoke_tests_parallel || 'none' }}
       THREAD_COUNT: ${{ inputs.smoke_tests_thread_count || 1 }}
     run: |
       chmod +x scripts/ci/run-maven-tests.sh
       ./scripts/ci/run-maven-tests.sh \
         "${{ inputs.environment }}" \
         "SmokeSuite" \
         "${{ inputs.test_retry_count || 1 }}" \
         "" \
         "-Dparallel=${{ inputs.smoke_tests_parallel || 'none' }} -DthreadCount=${{ inputs.smoke_tests_thread_count || 1 }}"
   ```

6. **For Playwright, update config**:
   ```yaml
   - name: Run Playwright Tests
     timeout-minutes: ${{ inputs.playwright_tests_timeout_minutes || 5 }}
     env:
       PLAYWRIGHT_WORKERS: ${{ inputs.playwright_tests_workers || 1 }}
     run: |
       cd playwright
       # Update playwright.config.ts or pass via environment variable
       workers=${{ inputs.playwright_tests_workers || 1 }} npm test
   ```

### Step-by-Step: Using CI/CD Scripts

**Available Scripts** (✅ Implemented):

1. **`scripts/ci/run-maven-tests.sh`** - Run Maven tests with configurable retry
2. **`scripts/ci/create-allure-env-properties.sh`** - Create Allure environment properties
3. **`scripts/ci/install-robot-framework.sh`** - Install Robot Framework dependencies
4. **`scripts/ci/verify-services.sh`** - Verify frontend/backend services are running
5. **`scripts/ci/wait-for-service.sh`** - Reusable utility for waiting for any service (used internally by other scripts)
6. **`scripts/ci/port-utils.sh`** - Reusable utility for port management (used internally by other scripts)

**Example: Using Allure Environment Properties Script**:
```yaml
- name: Create Allure Environment Properties
  run: |
    ./scripts/ci/create-allure-env-properties.sh \
      "${{ inputs.environment }}" \
      "${{ matrix.browser }}" \
      "${{ inputs.se_hub_port }}" \
      "${{ inputs.base_url }}" \
      "${{ inputs.test_suite }}" \
      "Grid.Type=Selenium Grid"
```

**Example: Using Service Verification Script**:
```yaml
- name: Verify Services Are Running
  if: inputs.base_url == 'http://localhost:3003' || ...
  run: |
    ./scripts/ci/verify-services.sh \
      "${{ inputs.base_url }}" \
      "${{ inputs.service_wait_timeout_seconds || 30 }}"
```

**Example: Using Robot Framework Installation Script**:
```yaml
- name: Install Robot Framework dependencies
  run: |
    ./scripts/ci/install-robot-framework.sh
```

**Example: Using Grid Wait with Timeout Input**:
```yaml
- name: Wait for Selenium Grid
  run: |
    ./scripts/ci/wait-for-grid.sh \
      "http://localhost:${{ inputs.se_hub_port }}/wd/hub/status" \
      "${{ inputs.grid_wait_timeout_seconds || 60 }}"
```

**Example: Using Service Waiting Utility Directly**:
```yaml
- name: Wait for Custom Service
  run: |
    ./scripts/ci/wait-for-service.sh \
      "http://localhost:8080/health" \
      "Custom Service" \
      60 \
      2
```

---

### Step-by-Step: Update Job Timeout (Using New Inputs)

**Scenario**: Use workflow input to set smoke tests timeout and retry count

1. **Open env-fe.yml** (or the calling workflow)

2. **Locate smoke-tests job** (around line 167)

3. **Update timeout-minutes to use input**:
   ```yaml
   # Before
   - name: Run Smoke Tests
     timeout-minutes: 5
   
   # After
   - name: Run Smoke Tests
     timeout-minutes: ${{ inputs.smoke_tests_timeout_minutes || 5 }}
   ```

4. **When calling workflow, specify timeout and retry count**:
   ```yaml
   # In calling workflow (ci.yml)
   uses: ./.github/workflows/env-fe.yml
   with:
     environment: 'test'
     test_retry_count: 2  # Retry failed tests twice
     smoke_tests_timeout_minutes: 7  # Increase timeout to 7 minutes
   ```

### Step-by-Step: Enable Parallel Execution via Input

**Scenario**: Use Maven test script with custom retry count

1. **Current implementation uses `scripts/ci/run-maven-tests.sh`**:
   ```yaml
   - name: Run Smoke Tests
     timeout-minutes: ${{ inputs.smoke_tests_timeout_minutes || 5 }}
     run: |
       chmod +x scripts/ci/run-maven-tests.sh
       ./scripts/ci/run-maven-tests.sh \
         "${{ inputs.environment }}" \
         "SmokeSuite" \
         "${{ inputs.test_retry_count || 1 }}"
   ```

2. **Script supports additional Maven arguments**:
   ```bash
   ./scripts/ci/run-maven-tests.sh \
     "test" \
     "SmokeSuite" \
     "2" \
     "" \
     "-Dcustom.property=value"
   ```

**Scenario**: Enable parallel execution for smoke tests via workflow input (Planned)

1. **Update workflow step to use parallel input** (when implemented):
   ```yaml
   - name: Run Smoke Tests
     timeout-minutes: ${{ inputs.smoke_tests_timeout_minutes || 5 }}
     env:
       PARALLEL_STRATEGY: ${{ inputs.smoke_tests_parallel || 'none' }}
       THREAD_COUNT: ${{ inputs.smoke_tests_thread_count || 1 }}
     run: |
       # Requires pom.xml to read <parallel> and <threadCount> from properties first
       ./scripts/ci/run-maven-tests.sh "${{ inputs.environment }}" SmokeSuite 1 "" \
         "-Dparallel=${{ inputs.smoke_tests_parallel || 'none' }} -DthreadCount=${{ inputs.smoke_tests_thread_count || 1 }}"
   ```

2. **When calling workflow, specify parallel settings**:
   ```yaml
   uses: ./.github/workflows/env-fe.yml
   with:
     environment: 'test'
     smoke_tests_parallel: 'tests'
     smoke_tests_thread_count: 4
   ```

**Note**: Explicit `pom.xml` plugin configuration wins over `-D` properties. To make parallelism configurable per run, change `pom.xml` to `<parallel>${surefire.parallel}</parallel>` with a default property, or use a Maven profile.

### Step-by-Step: Add New Test Job

**Scenario**: Add a new test job for regression tests

1. **Open env-fe.yml**

2. **Find similar job** (e.g., `smoke-tests`) and copy its structure

3. **Create new job**:
   ```yaml
   regression-tests:
     name: Regression Tests (${{ inputs.environment }})
     runs-on: ubuntu-latest
     if: inputs.enable_regression_tests == true
     
     # ... copy structure from smoke-tests ...
     
     steps:
       # ... setup steps ...
       
       - name: Run Regression Tests
         timeout-minutes: 5
         run: |
           ./scripts/ci/run-maven-tests.sh "${{ inputs.environment }}" RegressionSuite "${{ inputs.test_retry_count || 1 }}"
   ```

4. **Add input parameter** (if needed):
   ```yaml
   inputs:
     enable_regression_tests:
       description: 'Enable Regression Tests'
       type: boolean
       default: false
   ```

5. **Update aggregation job** (if needed):
   - Add `regression-tests` to `needs:` list in `environment-allure-report` job

---

## Common Update Scenarios

### Scenario 1: Tests Timing Out

**Symptoms**: Tests pass but job times out

**Solution**:
1. Check actual test execution time
2. Increase timeout in CI/CD workflow
3. Consider enabling parallel execution if tests are sequential
4. Optimize slow tests

**Example**:
- Smoke tests take 250 seconds (4.17 minutes)
- Timeout is 5 minutes
- **Fix**: Enable parallel execution to reduce execution time, OR if parallel is not possible, increase timeout via workflow input (not hardcoded)

### Scenario 2: Tests Failing Due to Resource Constraints

**Symptoms**: Tests fail with memory/CPU errors when running in parallel

**Solution**:
1. Reduce Maven Surefire thread count
2. Move classes into separate suites or jobs
3. Split tests into smaller suites
4. Disable parallel execution for problematic tests
5. Optimize tests to use less memory/CPU

**⚠️ Important**: Pipeline runners, memory, and other infrastructure resources **cannot be changed**. All solutions must work within existing resource constraints.

### Scenario 3: Flaky Tests in Parallel Execution

**Symptoms**: Tests pass sequentially but fail in parallel

**Solution**:
1. Check for shared state between tests
2. Ensure proper test isolation
3. Use `@BeforeMethod` and `@AfterMethod` for cleanup
4. Keep the driver per class (an instance field) or per thread (`ThreadLocal`); never share one across classes
5. Add retry logic

### Scenario 4: Need Faster Test Execution

**Solution**:
1. Split slow classes so more of them can run in parallel
2. Increase thread count (monitor resources - stay within existing limits)
3. Split large suites into smaller, parallel suites
4. Optimize slow tests
5. Use test sharding (split tests across multiple jobs)

**⚠️ Important**: Pipeline resources are fixed - optimize tests and parallelism within existing constraints.

---

## Validation Checklist

Before committing test suite changes:

### Suite Class Changes

- [ ] Suite class compiles (it references the test classes directly, so a missing class fails the build)
- [ ] Suite class name ends in `Suite`
- [ ] `run-maven-tests.sh` log shows only the suite's classes
- [ ] Tests run successfully locally
- [ ] CI/CD timeout is sufficient
- [ ] Documentation updated (if needed)

### Maven Configuration Changes

- [ ] `pom.xml` is valid XML
- [ ] Thread count doesn't exceed available resources (pipeline resources are fixed)
- [ ] Parallel strategy is appropriate
- [ ] All tests still pass
- [ ] No performance degradation
- [ ] Tests work within existing pipeline resource constraints
- [ ] Documentation updated

### Framework Configuration Changes

- [ ] Configuration file is valid
- [ ] Tests run successfully locally
- [ ] CI/CD execution is successful
- [ ] Performance impact is acceptable
- [ ] Documentation updated

### CI/CD Configuration Changes

- [ ] YAML syntax is valid
- [ ] Job names are unique
- [ ] Timeouts are appropriate
- [ ] Dependencies are correct
- [ ] Artifacts are uploaded correctly
- [ ] Tests run successfully in CI/CD
- [ ] Documentation updated

---

## Testing Changes

### Local Testing

```bash
# Test specific suite
./scripts/ci/run-maven-tests.sh dev SmokeSuite 1

# Test all suites
./mvnw -ntp test

# Test Playwright
cd playwright && npm test

# Test Cypress
cd cypress && npm run cypress:run
```

### CI/CD Testing

1. **Create feature branch**:
   ```bash
   git checkout -b update/test-suite-config
   ```

2. **Make changes**

3. **Commit and push**:
   ```bash
   git add .
   git commit -m "Update test suite configuration"
   git push origin update/test-suite-config
   ```

4. **Monitor CI/CD pipeline**

5. **Review test results**

6. **Merge if successful**

---

## Troubleshooting

### Tests Not Running in Parallel

**Check**:
1. Maven Surefire `<parallel>` is set (currently `classes`)
2. Thread count is > 1
3. The suite selects more than one class (methods within one class run one at a time)

### Timeout Issues

**Check**:
1. Actual test execution time
2. CI/CD timeout setting (can be adjusted via workflow inputs)
3. Resource constraints (pipeline resources are fixed - cannot be increased)
4. Test optimization opportunities
5. Parallel execution opportunities (within existing resource limits)

### Resource Exhaustion

**Check**:
1. Thread count is too high - reduce to stay within existing resource limits
2. Memory limits - optimize tests to use less memory
3. CPU usage - reduce parallelism if needed
4. Consider reducing parallelism or splitting tests

**⚠️ Important**: Pipeline resources (memory, CPU, runners) **cannot be increased**. All solutions must work within existing infrastructure constraints.

---

**Last Updated**: 2026-12-18  
**Maintained By**: Development Team  
**Review Frequency**: As needed when updating test configurations

