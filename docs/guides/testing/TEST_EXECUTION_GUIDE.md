# Test Execution Guide

## 📋 Overview

This document clarifies which tests run where and how to execute different test suites.

---

## 🎯 Test Organization

### **Total Tests: 77**

**UI Tests: 46**
- SmokeTests: 5 tests
- SimpleGridTest: 3 tests
- EnhancedGridTests: 8 tests
- DataDrivenTests: 19 tests
- NegativeTests: 7 tests
- AdvancedFeaturesTests: 7 tests

**API Tests: 31**
- BasicApiTests: 7 tests
- CrudApiTests: 7 tests
- ApiDataDrivenTests: 10 tests
- JsonValidationTests: 7 tests

---

## 🤖 CI/CD Pipeline (GitHub Actions)

### **What Runs Automatically:**

```
Build & Compile
  ↓
Smoke Tests (13 tests) ← SmokeSuite
  ├─ SmokeTests.java (5)
  ├─ SecretManagerSmokeTest.java (3, skipped without Google Cloud credentials)
  └─ PageObjectGeneratorBrowserTest.java (5)
  ↓
Grid Tests - chrome / firefox / edge ← SmokeSuite by default
  └─ CiSuite (SimpleGridTest + EnhancedGridTests, 11) when test_suite=ci
  └─ ExtendedSuite (50) when test_suite=extended
  ↓
Mobile Browser (8) ← MobileBrowserSuite · Responsive (12) ← ResponsiveSuite · Selenide (2) ← SelenideSuite
  ↓
Code Quality Checks
  ↓
Allure Report Generation
```

**Default run per environment:** Smoke (13) + Grid ×3 browsers (13 each) + Mobile Browser (8) + Responsive (12) + Selenide (2).

### **What Does NOT Run in CI/CD by Default:**

**Extended UI Tests (50 tests, `ExtendedSuite`)** run only when `test_suite=extended`:
- DataDrivenTests (16 tests)
- NegativeTests (7 tests)
- AdvancedFeaturesTests (7 tests)
- MobileBrowserTests and ResponsiveDesignTests (20 tests, which also run in their own jobs)

**API Tests (31 tests):**
- ❌ BasicApiTests
- ❌ CrudApiTests
- ❌ ApiDataDrivenTests
- ❌ JsonValidationTests

**Why Not in CI/CD:**
- Extended tests are for comprehensive local testing
- Keep CI/CD fast (< 10 minutes)
- Avoid slow/problematic tests
- Focus on critical path

---

## 🏃 Local Execution

### **Smoke Tests Only (Fastest - 2 min)**

```bash
./scripts/tests/run-smoke-tests.sh
```

**Runs:**
- SmokeTests.java (5 tests)
- Requires: Selenium Grid

---

### **Basic Grid Tests (Fast - 5 min)**

```bash
docker-compose up -d selenium-hub chrome-node-1
docker-compose run --rm tests -Dtest=CiSuite
docker-compose down
```

**Runs:**
- SimpleGridTest (3 tests)
- EnhancedGridTests (8 tests)
- **Total: 11 tests**

---

### **Extended UI Tests (Comprehensive - 10-15 min)**

```bash
docker-compose up -d selenium-hub chrome-node-1
docker-compose run --rm tests -Dtest=ExtendedSuite
docker-compose down
```

**Runs:**
- DataDrivenTests (16 tests)
- NegativeTests (7 tests)
- AdvancedFeaturesTests (7 tests)
- MobileBrowserTests (8 tests)
- ResponsiveDesignTests (12 tests)
- **Total: 50 tests**

**⚠️  Warning:** Some tests may fail due to:
- Bot detection (external sites)
- Network issues
- Slow page loads
- These are edge case tests for local validation

---

### **API Tests Only (Super Fast - about 10 sec)**

```bash
./scripts/tests/frameworks/run-api-tests.sh
```

**Runs:**
- `ApiSuite` (every class in `com.cjs.qa.junit.tests.api`): APIContractTests (3 template tests; their REST Assured calls are commented out)
- `src/test/robot/APITests.robot` (3 tests against JSONPlaceholder)
- **Total: 6 tests**

**Requires:** Java and Python 3 with pip. If `robotframework` or `robotframework-requests` is missing, the script installs them with `./scripts/ci/install-robot-framework.sh`. If pip refuses (an externally managed Python such as Homebrew's), run `python3 -m venv .venv && source .venv/bin/activate` and re-run; the script then fails rather than skipping the Robot tests. No Grid, no Docker.
**Just:** Network access to jsonplaceholder.typicode.com

---

### **All Tests (Complete Suite - 20+ min)**

```bash
# Start Grid
docker-compose up -d

# Run everything
./mvnw test

# Or specific suites
./mvnw test -Dtest=SmokeSuite,CiSuite

# Stop Grid
docker-compose down
```

**Runs:** All 77 tests (UI + API)

---

## 📊 Test Suites

Suites are JUnit Platform classes in `src/test/java/com/cjs/qa/suites/` (Surefire 3.6+ no longer runs TestNG suite XML files). Run one with `./mvnw test -Dtest=<Suite>` or `./scripts/ci/run-maven-tests.sh dev <Suite>`.

<!-- prettier-ignore-start -->
| Suite | Tests Included | Count | Purpose |
| -- | -- | -- | -- |
| `SmokeSuite` | SmokeTests, SecretManagerSmokeTest, PageObjectGeneratorBrowserTest | 13 | Fast critical path |
| `CiSuite` | SimpleGridTest, EnhancedGridTests | 11 | CI/CD Grid tests |
| `GridSuite` | EnhancedGridTests, SimpleGridTest (browser from `-Dbrowser`) | 11 | Grid checks |
| `ExtendedSuite` | DataDrivenTests, NegativeTests, AdvancedFeaturesTests, MobileBrowserTests, ResponsiveDesignTests | 50 | Comprehensive coverage |
| `MobileSuite` | MobileBrowserTests, ResponsiveDesignTests | 20 | Mobile and responsive |
| `MobileBrowserSuite` | MobileBrowserTests | 8 | Mobile emulation |
| `ResponsiveSuite` | ResponsiveDesignTests | 12 | Responsive layouts |
| `SelenideSuite` | HomePageTests | 2 | Selenide against the app |
| `ApiSuite` | every class in `com.cjs.qa.junit.tests.api` (APIContractTests) | 3 | API tests, no Grid or Docker |
<!-- prettier-ignore-end -->

---

## 🎯 Recommended Workflow

### **Before Committing:**
```bash
# Step 1: Quick API check (about 10 seconds)
./scripts/tests/frameworks/run-api-tests.sh

# Step 2: Quick UI smoke test (2 minutes)
./scripts/tests/run-smoke-tests.sh

# If both pass → commit!
```

### **Weekly Comprehensive Run:**
```bash
# Full test suite
docker-compose up -d
docker-compose run --rm tests -Dtest=ExtendedSuite
docker-compose down
```

### **CI/CD (Automatic):**
```
Every push to main:
  ├─ Smoke tests (5 tests)
  ├─ Grid tests Chrome (11 tests)
  ├─ Grid tests Firefox (11 tests)
  └─ Allure report deployed to GitHub Pages
```

---

## 🐛 Troubleshooting

### **"Test timed out after 5 minutes"**

**Check which test suite is running:**
```bash
# If it says "Run Smoke Tests" → SmokeSuite
#   Should only run SmokeTests, SecretManagerSmokeTest, PageObjectGeneratorBrowserTest (13 tests)

# If it says "Run Grid Tests" → SmokeSuite, or CiSuite / ExtendedSuite from test_suite
```

**If extra tests are running unexpectedly:**
- Check the log line `Suite: <Name>Suite` from `run-maven-tests.sh`
- Confirm Maven got `-Dtest=<Name>Suite`
- See [Surefire Suite Scoping](../infrastructure/SUREFIRE_SUITE_SCOPING.md)

### **"Grid not ready"**

**Check Grid status:**
```bash
curl http://localhost:4444/wd/hub/status | jq '.'
```

**Should show:**
```json
{
  "value": {
    "ready": true,
    "nodes": [...]
  }
}
```

**If nodes: []:**
- Event bus not connecting
- Check SE_EVENT_BUS_HOST setting
- Verify ports 4442 and 4443 exposed

---

## 📈 Test Execution Times

<!-- prettier-ignore-start -->
| Test Suite | Time | Tests |
| -- | -- | -- |
| API Tests | about 10 sec | 6 |
| Smoke Tests | 2-3 min | 5 |
| CI Grid Tests | 5-8 min | 11 |
| Extended Tests | 10-15 min | 30 |
| **Everything** | **20-25 min** | **77** |
<!-- prettier-ignore-end -->

---

## ✅ Quick Reference

**Fast Feedback (< 3 min):**
```bash
./scripts/tests/frameworks/run-api-tests.sh        # 10 sec
./scripts/tests/run-smoke-tests.sh      # 2 min
```

**Standard Testing (< 10 min):**
```bash
./scripts/tests/frameworks/run-api-tests.sh
docker-compose run --rm tests -Dtest=CiSuite
```

**Comprehensive (20+ min):**
```bash
./mvnw test  # Everything
```

**Individual Test Class:**
```bash
./mvnw test -Dtest=BasicApiTests          # API
docker-compose run --rm tests -Dtest=SmokeTests  # UI
```

---

## 🎓 Best Practices

1. **Run API tests first** (fastest feedback)
2. **Run smoke tests before commit** (critical path)
3. **Run extended tests weekly** (comprehensive)
4. **Let CI/CD handle Grid tests** (automatic on push)
5. **Check Allure reports** (https://cscharer.github.io/full-stack-qa/)

---

## 📝 Notes

- Extended tests may have timeouts (designed for edge cases)
- API tests require network access
- UI tests require Selenium Grid
- All tests generate Allure reports
- Logs available in target/logs/
- Maven Surefire runs both JUnit Jupiter and TestNG; JUnit tests with `@Disabled` are skipped. See `results/RESULTS.md` and [TEST_SUITES_REFERENCE.md](TEST_SUITES_REFERENCE.md) for test discovery and pipeline baseline.
