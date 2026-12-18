# Surefire Suite Scoping (CI Maven Jobs)

**Status**: Active  
**Related**: [Pipeline Workflow](PIPELINE_WORKFLOW.md), [Test Suites Reference](../testing/TEST_SUITES_REFERENCE.md), [Results baseline](../../../results/RESULTS.md)  
**Script**: `scripts/ci/run-maven-tests.sh`

---

## Purpose

FE CI jobs (Smoke, Grid, Mobile, Responsive, Selenide) must run **only** the classes their suite selects. They must **not** also execute the broader tree under `src/test/java/com/cjs/qa`.

**This has happened before** (including on Dependabot PRs such as jsoup bumps). When it happens, logs show the expected suite class (for example `MobileBrowserTests`) and then many unrelated classes such as `CommandLineTests`, `FSOTests`, `SecureConfigTest`, `AtlassianTests`, `GTWAPIMethodsTests`, and similar packages. Those extras are not part of the FE job and must stay out of the run.

Do **not** “fix” this by skipping Cypress, Playwright, Robot, Vibium, Grid, Mobile, Responsive, BE, or FS for dependency PRs. Those jobs should keep running. The bug is **suite pollution**, not “too many FE jobs.”

---

## How suites work (Surefire 3.6+)

Since Surefire 3.6, one provider (`surefire-junit-platform`) runs every framework. TestNG classes run through the TestNG JUnit Platform engine, which Surefire adds automatically. TestNG suite XML files (`suiteXmlFiles`) are no longer supported, and the build fails if they are set.

Each CI suite is a JUnit Platform `@Suite` class in `src/test/java/com/cjs/qa/suites/` that lists its test classes with `@SelectClasses`:

```java
@Suite
@SelectClasses({SmokeTests.class, SecretManagerSmokeTest.class, PageObjectGeneratorBrowserTest.class})
public class SmokeSuite {}
```

`scripts/ci/run-maven-tests.sh` runs a suite with `-Dtest=<Name>Suite`. Surefire then runs only that suite class, and the suite runs only the classes it selects. Suite class names end in `Suite`, so Surefire's default include patterns (`*Test`, `*Tests`, `*TestCase`) never pick them up in a plain `mvn test`.

---

## Required behavior

<!-- prettier-ignore-start -->
| Job | Suite | Must run | Must not run |
| -- | -- | -- | -- |
| Smoke Tests | `SmokeSuite` | `SmokeTests`, `SecretManagerSmokeTest`, `PageObjectGeneratorBrowserTest` | Other `com.cjs.qa.*` classes |
| Grid Tests | From `test_suite`: `SmokeSuite`, `CiSuite`, or `ExtendedSuite` | Suite classes only | Same |
| Mobile Browser | `MobileBrowserSuite` | `MobileBrowserTests` | Same |
| Responsive Design | `ResponsiveSuite` | `ResponsiveDesignTests` | Same |
| Selenide | `SelenideSuite` | `HomePageTests` | Same |
| Cypress / Playwright / Robot / Vibium | (non-Maven) | Their own runners | N/A — always run on normal PRs |
<!-- prettier-ignore-end -->

Pipeline FE/BE/FS job selection is unchanged for Dependabot and other PRs: still the normal matrix. Only Maven Surefire execution inside a suite job is scoped.

---

## Implementation

`scripts/ci/run-maven-tests.sh`:

1. Resolves the suite argument to a class in `com.cjs.qa.suites`. It accepts `SmokeSuite`, `smoke`, `mobile-browser`, or an old name such as `testng-smoke-suite.xml`.
2. Fails if that suite class doesn't exist.
3. Runs `./mvnw test -Dtest=<Name>Suite`.

Settings that used to live in the suite XML files now live elsewhere:

<!-- prettier-ignore-start -->
| Setting | Where it lives now |
| -- | -- |
| Allure reporting | `allure-jupiter` reports every JUnit Platform engine, TestNG included. Don't add `allure-testng` back: TestNG tests would be recorded several times. |
| Retry on failure | `GlobalRetryListener`, registered in `src/test/resources/META-INF/services/org.testng.ITestNGListener` |
| Parallelism | `pom.xml` Surefire `<parallel>classes</parallel>`. Most TestNG classes keep their WebDriver in an instance field, so methods within one class must not run in parallel. |
| Browser for Grid tests | `-Dbrowser=<chrome\ | firefox\ | edge>` (the CI Grid matrix passes it) |
<!-- prettier-ignore-end -->

---

## How to verify in CI logs

A healthy suite job looks like:

```text
Using auto detected provider org.apache.maven.surefire.junitplatform.JUnitPlatformProvider
TestNG is present. Adding per default org.junit.support:testng-engine:...
Tests run: N, ... -- in com.cjs.qa.junit.tests.SmokeTests
Tests run: 0, ... -- in com.cjs.qa.suites.SmokeSuite
```

and does **not** show:

```text
Running com.cjs.qa.utilities.CommandLineTests
Running com.cjs.qa.utilities.FSOTests
Running com.cjs.qa.junit.tests.AtlassianTests
```

If those lines appear after a suite job, suite scoping has regressed. Fix `run-maven-tests.sh` or the suite class; do not disable FE frameworks.

---

## Local check

```bash
./scripts/ci/run-maven-tests.sh dev MobileBrowserSuite 1
```

Confirm Surefire reports only `MobileBrowserTests` plus the suite class itself (0 tests), not utilities/domain JUnit classes.

---

## Related history

- JUnit 6 migration increased automatic discovery of `@Test` methods under `com.cjs.qa` (see `docs/work/framework/20260124_JUNIT_4_TO_6_MIGRATION_GUIDE.md`).
- That migration also commented out the smoke, grid, CI and Selenide suite classes, plus `DataDrivenTests` and `NegativeTests` in the extended suite, labelled "Windows-specific". None depend on Windows. They failed because Surefire ran methods in parallel against one shared WebDriver. Since December 2026 they run again, with class-level parallelism.
- Until Surefire 3.6, both the TestNG and JUnit Platform providers ran, and suite jobs relied on `-Dsurefire.excludes=**/*` to block JUnit discovery. Selecting a single suite class with `-Dtest` replaces that.
