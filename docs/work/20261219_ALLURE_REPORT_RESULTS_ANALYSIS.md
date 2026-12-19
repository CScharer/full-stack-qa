# Allure Report Results Analysis

**Date**: 2026-12-19  
**Status**: 🚧 **IMPLEMENTED** on branch `fix/allure-report-results` (see [Implementation](#-implementation)); verified locally with this run's artifacts, awaiting a CI run  
**Report**: [Published Allure report (Results tab)](https://cscharer.github.io/full-stack-qa/#results)  
**Pipeline run analyzed**: [`main` push run 50388638595](https://github.com/CScharer/full-stack-qa/actions/runs/50388638595) (2026-12-18, the run that published the current report)

---

## 📋 Summary

The published report shows **197 results (188 passed, 9 skipped)**. That number is accurate for what reached the report, but the report is missing a large part of what the pipeline actually ran:

- **All 156 Selenium Grid results are dropped** (Chrome, Firefox, Edge, and Safari, in each of DEV, TEST, and PROD). That is why there is no per-browser section to find.
- **Data-provider runs are collapsed to one result per test.** Responsive Design uploads 12–13 results per environment but the report keeps 5; Mobile Browser uploads 8 and keeps 5.
- **BE performance results (Locust, and on weekly runs JMeter and Gatling) never appear.** Their conversion to Allure fails.
- **TestNG-based test names look like `[0] [DEV]`** instead of the method name.
- **The per-environment reports leave out Cypress, Playwright, Robot Framework, and Vibium**, as well as the Grid results.
- **Some report groups show Java class names** (`com.cjs.qa.junit.tests.mobile.MobileBrowserTests`), and no group says which framework or browser it uses.

Each problem is explained below, with the approved fix under it.

---

## 🗺️ How Pipeline Jobs Feed the Report

Two kinds of Allure report are built, and both read the same uploaded test results:

- **Per-environment reports**: one **Allure Report (ENV)** job at the end of each Test FE run (`env-fe.yml`). It uploads a downloadable `allure-report-<env>` artifact (kept 7 days). It is **not** published to GitHub Pages.
- **Combined report**: one **Combined Allure Report** job in `ci.yml` that reads all three environments plus BE and FS results. This is the report on GitHub Pages (`#results`).

Solid arrows are results that reach the report; dashed arrows marked ❌ are results that are uploaded but lost. The diagrams show the analyzed run (before the fix), one per environment. Result counts are raw results uploaded by each job.

### DEV

```mermaid
flowchart LR
    subgraph DEV["Test FE (DEV)"]
        subgraph D_TESTNG["TestNG Jobs"]
            D_SMOKE["Smoke Tests Job (13)"]
            D_MOBILE["Mobile Browser Tests Job (8)"]
            D_RESP["Responsive Design Tests Job (13)"]
            D_SELENIDE["Selenide Tests Job (2)"]
        end
        subgraph D_GRID["Grid Tests Jobs (52)"]
            D_GRIDJOBS["Chrome, Firefox, Edge, And Safari<br/>13 Results Each"]
        end
        subgraph D_CONV["Other Framework Jobs (40)"]
            D_OTHER["Cypress (10), Playwright (19)<br/>Robot Framework (5), Vibium (6)"]
        end
    end

    subgraph D_BEFS["Test BE (DEV) And Test FS (DEV)"]
        D_LOCUST["BE Tests - Locust Job"]
        D_ART["FS Tests - Artillery Job (1)"]
    end

    D_CONVBE["Convert BE Results To Allure Job"]
    D_ENVREPORT["Allure Report (DEV) Job<br/>Per-Environment Report"]
    D_ARTIFACT["DEV Allure Report Artifact<br/>Download Only, 7 Days"]
    COMBINED["Combined Allure Report Job<br/>All Environments"]

    D_TESTNG -- "36 Results, Copied As-Is" --> D_ENVREPORT
    D_GRID -. "52 Results ❌ Never Downloaded" .-> D_ENVREPORT
    D_CONV -. "❌ Not Converted In This Job" .-> D_ENVREPORT
    D_ENVREPORT --> D_ARTIFACT

    D_TESTNG -- "25 Results (Retries And Data Rows Collapsed)" --> COMBINED
    D_GRID -. "52 Results ❌ Never Downloaded" .-> COMBINED
    D_CONV -- "40 Results (Converted To Allure)" --> COMBINED
    D_ART -- "1 Result" --> COMBINED
    D_LOCUST -- "CSV Files" --> D_CONVBE
    D_CONVBE -. "❌ Converter Not Found, 0 Results" .-> COMBINED
```

### TEST

```mermaid
flowchart LR
    subgraph TEST["Test FE (TEST)"]
        subgraph T_TESTNG["TestNG Jobs"]
            T_SMOKE["Smoke Tests Job (13)"]
            T_MOBILE["Mobile Browser Tests Job (8)"]
            T_RESP["Responsive Design Tests Job (12)"]
            T_SELENIDE["Selenide Tests Job (2)"]
        end
        subgraph T_GRID["Grid Tests Jobs (52)"]
            T_GRIDJOBS["Chrome, Firefox, Edge, And Safari<br/>13 Results Each"]
        end
        subgraph T_CONV["Other Framework Jobs (40)"]
            T_OTHER["Cypress (10), Playwright (19)<br/>Robot Framework (5), Vibium (6)"]
        end
    end

    subgraph T_BEFS["Test BE (TEST) And Test FS (TEST)"]
        T_LOCUST["BE Tests - Locust Job"]
        T_ART["FS Tests - Artillery Job (1)"]
    end

    T_CONVBE["Convert BE Results To Allure Job"]
    T_ENVREPORT["Allure Report (TEST) Job<br/>Per-Environment Report"]
    T_ARTIFACT["TEST Allure Report Artifact<br/>Download Only, 7 Days"]
    COMBINED["Combined Allure Report Job<br/>All Environments"]

    T_TESTNG -- "35 Results, Copied As-Is" --> T_ENVREPORT
    T_GRID -. "52 Results ❌ Never Downloaded" .-> T_ENVREPORT
    T_CONV -. "❌ Not Converted In This Job" .-> T_ENVREPORT
    T_ENVREPORT --> T_ARTIFACT

    T_TESTNG -- "25 Results (Retries And Data Rows Collapsed)" --> COMBINED
    T_GRID -. "52 Results ❌ Never Downloaded" .-> COMBINED
    T_CONV -- "40 Results (Converted To Allure)" --> COMBINED
    T_ART -- "1 Result" --> COMBINED
    T_LOCUST -- "CSV Files" --> T_CONVBE
    T_CONVBE -. "❌ Converter Not Found, 0 Results" .-> COMBINED
```

### PROD

PROD has no BE or FS jobs, so it has no Locust or Artillery results.

```mermaid
flowchart LR
    subgraph PROD["Test FE (PROD)"]
        subgraph P_TESTNG["TestNG Jobs"]
            P_SMOKE["Smoke Tests Job (13)"]
            P_MOBILE["Mobile Browser Tests Job (8)"]
            P_RESP["Responsive Design Tests Job (12)"]
            P_SELENIDE["Selenide Tests Job (2)"]
        end
        subgraph P_GRID["Grid Tests Jobs (52)"]
            P_GRIDJOBS["Chrome, Firefox, Edge, And Safari<br/>13 Results Each"]
        end
        subgraph P_CONV["Other Framework Jobs (40)"]
            P_OTHER["Cypress (10), Playwright (19)<br/>Robot Framework (5), Vibium (6)"]
        end
    end

    P_ENVREPORT["Allure Report (PROD) Job<br/>Per-Environment Report"]
    P_ARTIFACT["PROD Allure Report Artifact<br/>Download Only, 7 Days"]
    COMBINED["Combined Allure Report Job<br/>All Environments"]

    P_TESTNG -- "35 Results, Copied As-Is" --> P_ENVREPORT
    P_GRID -. "52 Results ❌ Never Downloaded" .-> P_ENVREPORT
    P_CONV -. "❌ Not Converted In This Job" .-> P_ENVREPORT
    P_ENVREPORT --> P_ARTIFACT

    P_TESTNG -- "25 Results (Retries And Data Rows Collapsed)" --> COMBINED
    P_GRID -. "52 Results ❌ Never Downloaded" .-> COMBINED
    P_CONV -- "40 Results (Converted To Allure)" --> COMBINED
```

### Combined Report

```mermaid
flowchart LR
    DEVIN["DEV Results<br/>65 FE + 1 FS"]
    TESTIN["TEST Results<br/>65 FE + 1 FS"]
    PRODIN["PROD Results<br/>65 FE"]
    COMBINED["Combined Allure Report Job<br/>Merge, Label, Deduplicate"]
    PAGES["GitHub Pages<br/>Results Tab"]

    DEVIN --> COMBINED
    TESTIN --> COMBINED
    PRODIN --> COMBINED
    COMBINED -- "197 Results Total" --> PAGES
```

### What each report contains (analyzed run)

<!-- prettier-ignore-start -->
| Report | Where to find it | Results (DEV / TEST / PROD) | Missing |
| -- | -- | -- | -- |
| Allure Report (ENV) | `allure-report-<env>` artifact on the Test FE run | 36 / 35 / 35 | Grid (52 each), and Cypress, Playwright, Robot, and Vibium (40 each). Names are `[0]`-style and nothing is deduplicated or labeled |
| Combined | GitHub Pages `#results` | 66 / 66 / 65 | Grid (52 each), Locust, and collapsed retries and data rows |
<!-- prettier-ignore-end -->

The per-environment reports never include Cypress, Playwright, Robot Framework, or Vibium, even though those jobs ran. Their artifacts hold raw framework output (JSON or XML), and only the **Combined Allure Report** job converts it to Allure format. This is separate from the Grid bug (see [Issue 5](#-issue-5-per-environment-reports-leave-out-four-frameworks)).

After this branch, the per-environment reports have 127 results each and the combined report 385 (see [Expected Result](#-expected-result)).

### Where each result shows up on the Results tab

Group names below are from the analyzed run; [Issue 6](#-issue-6-group-names) lists the new names.

<!-- prettier-ignore-start -->
| Report group (suite) | Pipeline job that produced it | Results in report (DEV / TEST / PROD) | Notes |
| -- | -- | -- | -- |
| Smoke Tests | Smoke Tests (`smoke-tests`) | 8 / 8 / 8 | `SmokeTests` (5) + `SecretManagerSmokeTest` (3, always skipped) |
| `com.cjs.qa.utilities.PageObjectGeneratorBrowserTest` | Smoke Tests (`smoke-tests`) | 5 / 5 / 5 | Part of `SmokeSuite`, but has no `@Epic`, so it gets its own group |
| `com.cjs.qa.junit.tests.mobile.MobileBrowserTests` | Mobile Browser Tests | 5 / 5 / 5 | 4 device runs collapsed to 1 |
| `com.cjs.qa.junit.tests.mobile.ResponsiveDesignTests` | Responsive Design Tests | 5 / 5 / 5 | 8 viewport runs collapsed to 1 |
| Selenide Tests | Selenide Tests | 2 / 2 / 2 | |
| Cypress Tests | Cypress Tests | 10 / 10 / 10 | Converted from Cypress output |
| Playwright Tests | Playwright Tests | 19 / 19 / 19 | Converted from Playwright output |
| Robot Framework Tests | Robot Framework Tests | 5 / 5 / 5 | Converted from Robot output |
| Vibium Tests | Vibium Tests | 6 / 6 / 6 | Converted from Vibium output |
| Artillery Load Tests | Test FS (`env-fs.yml`) | 1 / 1 / - | FS runs in DEV and TEST only |
| *(none)* | Grid Tests - Chrome, Firefox, Edge, Safari | 0 / 0 / 0 | 52 uploaded per environment, never downloaded by the report jobs |
| *(none)* | Test BE - Locust | 0 / 0 / - | Converter script not found |
| *(none)* | Test FE SS (snapshot tests) | - | Vitest snapshot tests; they produce no Allure output by design |
<!-- prettier-ignore-end -->

**Total**: 24 + 15 + 15 + 15 + 6 + 30 + 57 + 15 + 18 + 2 = **197**.

### What the 9 skipped results are

All 9 are `SecretManagerSmokeTest` (3 tests x 3 environments), skipped with "Google Cloud credentials not available". CI has no Google Cloud credentials, so these always skip.

---

## 🔍 Issue 1: Names Like `[0] [DEV]`

**What you see**: `[0] [DEV] DEV`, `[7] (1920, 1080), Desktop (Full HD) [DEV] DEV`.

**Why**:
- The TestNG tests run on the JUnit Platform, and Allure records them with its JUnit 5 adapter (`allure-jupiter` in `pom.xml`). That adapter names a result after the JUnit Platform display name.
- For a TestNG method, that display name is the **invocation index**, not the method name. A raw result from the run above has `"name": "[0]"`, while `fullName` is `com.cjs.qa.junit.tests.SmokeTests.smokeTestFormInput` and the `testMethod` label is `smokeTestFormInput`.
- `[0]` is the first (only) run of a normal test. `[7] (1920, 1080), Desktop (Full HD)` is run #7 of a data-provider test, followed by its arguments.
- `scripts/ci/add-environment-labels.sh` then appends ` [DEV]` to the name. The grey `DEV` on the right is the **Environment** parameter.

**Affected**: Smoke, PageObjectGenerator, Mobile, Responsive, and Selenide (every TestNG test). Cypress, Playwright, Robot, Vibium, and Artillery have real names because their converters set the name.

**Planned fix (Option A)**: In `scripts/ci/add-environment-labels.sh`, rebuild the name from the `testMethod` label and keep any data-provider arguments, for example `smokeTestFormInput [DEV]` and `testResponsiveBreakpoints (1920, 1080), Desktop (Full HD) [DEV]`. The raw results keep their `[0]` names; only the report changes.

---

## 🔍 Issue 2: Grid Test Results (Per Browser) Are Missing

**Uploaded** (per environment): `grid-results-chrome-<env>`, `grid-results-firefox-<env>`, `grid-results-edge-<env>`, and `grid-results-safari-<env>`, 13 results each. That is 156 results in total, and **0** of them are in the report.

**Why**:

1. **The Grid artifacts are never downloaded.** The Combined Allure Report job in `ci.yml` and the per-environment Allure Report job in `env-fe.yml` download artifacts with the pattern `*-results-<env>`. The Grid artifacts are named `grid-results-<browser>-<env>`, so they end in `-chrome-dev`, not `-results-dev`, and never match. The DEV download in the run above found 47 artifacts and downloaded 10, none of them Grid artifacts.
2. **They would also have been merged as retries.** The Grid jobs run the same `SmokeSuite` tests as the Smoke Tests job. Without a Browser parameter, every copy gets the same `historyId` (test + environment), and `scripts/ci/deduplicate-testng-retries.sh` keeps one result per `historyId`. `merge-allure-results.sh` already adds the Browser parameter when the path contains `grid-results-<browser>-`, so each artifact needs to keep its own folder when downloaded.

(Of the 544 results deduplication removed in that run, most were Playwright retries, which is intended.)

**Note on Safari**: the Safari artifacts show 5 passed and 8 skipped per environment. The 5 `PageObjectGeneratorBrowserTest` tests are skipped on Safari (plus the 3 `SecretManagerSmokeTest` skips every browser has).

**Planned fix (Options B and E)**:
- **Option B**: Download the `grid-results-*` artifacts without `merge-multiple` (so each keeps its folder) in both the combined report (`ci.yml`, GitHub Pages) and the per-environment reports (`env-fe.yml`). The existing browser marker and `historyId` logic then add a Browser parameter and keep each browser separate. Keep both Chrome sets: the Smoke Tests job's results and a separate `[CHROME]` Grid set, alongside `[FIREFOX]`, `[EDGE]`, and `[SAFARI]`.
- **Option E**: Give each browser's Grid results its own top-level group on the Results tab: "GUI-Selenium Grid Tests (Chrome)", "GUI-Selenium Grid Tests (Firefox)", "GUI-Selenium Grid Tests (Edge)", and "GUI-Selenium Grid Tests (Safari)", each listing its tests by environment (the `GUI-` and "Selenium" prefixes come from [Issue 6](#-issue-6-group-names)). The Smoke Tests job's results stay in their own Smoke Tests groups.

---

## 🔍 Issue 3: Data-Provider Runs Are Collapsed

**Responsive Design** (`testResponsiveBreakpoints`, 8 viewports) and **Mobile Browser** (`testResponsiveDesignMultipleDevices`, 4 devices) run once per data row, but the report keeps one row per test. In the screenshot, `[7] (1920, 1080), Desktop (Full HD)` is the only viewport left for DEV.

**Why**: `add-environment-labels.sh` rewrites `historyId` from `fullName` + environment + Allure parameters. The JUnit 5 adapter does not record TestNG data-provider arguments as Allure parameters, so every data row gets the same `historyId`, and deduplication keeps one.

**What is deduplicated correctly**: Responsive DEV uploaded 13 results because `testMobileFontLegibility` failed once and passed on its TestNG retry. Keeping only the passed attempt is the intended behavior.

**Planned fix (Option C)**: Add the run index and data-provider arguments (from the original name, for example `[7] (1920, 1080), Desktop (Full HD)`) to the `historyId` only, so each data row is a separate result while real retries of the same row still merge. No new visible Allure parameter; the arguments show in the name from Option A.

---

## 🔍 Issue 4: BE Performance Results (Locust, JMeter, Gatling) Are Missing

The `locust-be-results-<env>` artifacts contain only Locust CSV and HTML files. **Convert BE Results to Allure** logs "Could not detect environment from BE results structure" and "Conversion script returned non-zero exit code, but continuing...", and produces no Allure results. The pipeline does not fail, so this is easy to miss.

**Why** (four bugs, found while implementing the fix):

1. **The converter is never run.** `scripts/ci/prepare-be-results.sh` calls `./scripts/convert-performance-to-allure.sh`, but the script now lives in `scripts/reporting/`. The log shows "No such file or directory".
2. **The environment is not detected.** The job passes folders named `be-results-dev` and `be-results-test`, but the detection pattern expects a hyphen before `be-results-<env>`.
3. **The request counts would be doubled.** The converter looks for a `Total` row, but Locust writes an `Aggregated` row. Its fallback sums every row, including `Aggregated`, so a run with 144 requests would report 288.
4. **The shared metadata helper is not loaded.** The converter sources `scripts/reporting/ci/allure-metadata-utils.sh`, which does not exist, so it silently uses a built-in copy.

**Weekly runs (JMeter and Gatling)**: push and nightly runs only run a 30-second Locust smoke test. The weekly Sunday run (`be_test_type=all`) also runs three longer Locust tests, two JMeter tests, and two Gatling simulations. The [Dec 6 weekly run](https://github.com/CScharer/full-stack-qa/actions/runs/47679900424) shows three more problems:

5. **JMeter and Gatling results are never converted.** `ci.yml` downloads every `<tool>-be-results-<env>` artifact into one flat `be-results-<env>` folder, so JMeter's `.jtl` files are in `results/` and Gatling's reports are in `<simulation>-<timestamp>/` folders. `prepare-be-results.sh` only looked for files one level deep in a path containing "jmeter" or "gatling", which never matches.
6. **All three tools share one group.** The converter labels every result "Performance Tests".
7. **The Locust Web Load Test is not converted.** The converter only reads the API Load, Quick Smoke, and Comprehensive CSVs.

The job also runs `prepare-be-results.sh` once per environment in the same workspace without clearing `target/locust`, `target/jmeter`, or `target/gatling`, so a TEST conversion could include files left over from DEV.

**Weekly runs can lose their weekly tests.** `determine-schedule-type` in `ci.yml` picked weekly or nightly from the current day (`date -u +%w`). GitHub can start a scheduled run hours late: the [Dec 14 weekly run](https://github.com/CScharer/full-stack-qa/actions/runs/49184230600) started Monday 00:19 UTC, so it ran as nightly and only ran the Locust Quick Smoke test. Scheduled BE tests run in DEV only, which is intended.

**Planned fix (Option D)**: Fix all of the above. Show each Locust test as **one result per environment with the stats as parameters**, like the Artillery results, and give each tool its own group: "API-Locust Load Tests (HTTP)", "API-JMeter Load Tests (HTTP)", and "API-Gatling Load Tests (HTTP)" (matching "API-Artillery Load Tests (HTTP)"), with the JMeter and Locust Web Load Tests in "UI-JMeter Load Tests (HTTP)" and "UI-Locust Load Tests (HTTP)" because they hit the frontend (the prefixes and "(HTTP)" come from [Issue 6](#-issue-6-group-names)). Decide weekly or nightly from the cron that fired (`github.event.schedule`), not the current day.

---

## 🔍 Issue 5: Per-Environment Reports Leave Out Four Frameworks

Each **Allure Report (ENV)** job in `env-fe.yml` downloads the Cypress, Playwright, Robot Framework, and Vibium artifacts, but none of their results appear in the report.

**Why**: those artifacts hold raw framework output (`cypress-results.json`, Playwright `junit.xml`, Robot `output.xml`, and `vitest-results.json`), not Allure JSON. `scripts/ci/prepare-environment-allure-results.sh` only copied existing Allure result files, so it skipped them. Only `prepare-combined-allure-results.sh` ran the converters.

**Fix (Option F)**: `prepare-environment-allure-results.sh` finds each framework's output file and runs the same converter the combined report uses (`convert-cypress-to-allure.sh`, `convert-playwright-to-allure.sh`, `convert-robot-to-allure.sh`, and `convert-vibium-to-allure.sh`) before labeling and deduplication. A failed conversion logs a warning and the report is still generated.

---

## 🔍 Issue 6: Group Names

**What you see**: three groups use the Java class name, because those classes have no Allure suite and the JUnit 5 adapter falls back to the class name. No group name says which framework its tests use.

**Fix (Option G)**: `add-environment-labels.sh` names every group in three parts:

1. **Framework**: every group whose tests use Selenium WebDriver directly gets a "Selenium" prefix. Cypress, Playwright, Robot Framework, Selenide, and Vibium already start with their framework's name.
2. **Browser**: every browser group ends with the browser it runs in, in parentheses. The Grid groups take it from the artifact (Option E). The other groups each run in one browser in CI, so it comes from a fixed list: Cypress runs in Electron (`cypress run` has no `--browser`), Playwright runs only its `chromium` project when `CI` is set, Robot Framework, Selenide, and the Selenium groups use the Chrome Grid node, and Vibium launches Chrome. If a framework's CI browser changes, update the list in `add-environment-labels.sh` too.
3. **Test layer**: then every group gets a layer prefix. Load test groups have no browser (Locust `HttpUser` and JMeter `HTTPSamplerProxy` send plain HTTP requests, and Gatling and Artillery do too), so they end with "(HTTP)" instead. The JMeter and Locust Web Load Tests hit the frontend, so they get `UI-` and move to their own "UI-JMeter Load Tests" and "UI-Locust Load Tests" groups. The other load tests (Artillery, Gatling, and the JMeter and Locust API tests) get `API-`, Vibium gets `AI-`, and everything else gets `GUI-`.

<!-- prettier-ignore-start -->
| Before | After |
| -- | -- |
| Smoke Tests | GUI-Selenium Smoke Tests (Chrome) |
| `com.cjs.qa.utilities.PageObjectGeneratorBrowserTest` | GUI-Selenium Smoke Tests - PageObjectGeneratorBrowserTest (Chrome) |
| `com.cjs.qa.junit.tests.mobile.MobileBrowserTests` | GUI-Selenium Mobile Browser Tests (Chrome) |
| `com.cjs.qa.junit.tests.mobile.ResponsiveDesignTests` | GUI-Selenium Responsive Design Tests (Chrome) |
| *(new, Option E)* | GUI-Selenium Grid Tests (Chrome), (Edge), (Firefox), and (Safari) |
| Cypress Tests, Playwright Tests | GUI-Cypress Tests (Electron), GUI-Playwright Tests (Chromium) |
| Robot Framework Tests, Selenide Tests | GUI-Robot Framework Tests (Chrome), GUI-Selenide Tests (Chrome) |
| Vibium Tests | AI-Vibium Tests (Chrome) |
| Artillery Load Tests | API-Artillery Load Tests (HTTP) |
| Performance Tests (Locust, JMeter, and Gatling together) | API-Locust Load Tests (HTTP), API-JMeter Load Tests (HTTP), API-Gatling Load Tests (HTTP), UI-Locust Load Tests (HTTP), UI-JMeter Load Tests (HTTP) (Option D) |
<!-- prettier-ignore-end -->

---

## 📈 Expected Result

After Options A–G, using the analyzed run's artifacts:

- **Combined report (GitHub Pages)**: 197 + 156 (Grid) + 21 (7 more Responsive viewports x 3 environments) + 9 (3 more Mobile devices x 3 environments) + 2 (Locust, DEV and TEST) = **385 results** (129 DEV, 129 TEST, 127 PROD).
- **Per-environment reports**: **127 results each**, up from 36 / 35 / 35. That is every FE result for the environment; Locust and Artillery run in other workflows and appear only in the combined report.

<!-- prettier-ignore-start -->
| Report group | Combined (all environments) | Per-environment report |
| -- | -- | -- |
| AI-Vibium Tests (Chrome) | 18 | 6 |
| API-Artillery Load Tests (HTTP) | 2 | - |
| API-Gatling Load Tests (HTTP) | weekly runs only (2 per environment) | - |
| API-JMeter Load Tests (HTTP) | weekly runs only (1 per environment) | - |
| API-Locust Load Tests (HTTP) | 2 (push run; 2 more per environment on weekly runs) | - |
| GUI-Cypress Tests (Electron) | 30 | 10 |
| GUI-Playwright Tests (Chromium) | 57 | 19 |
| GUI-Robot Framework Tests (Chrome) | 15 | 5 |
| GUI-Selenide Tests (Chrome) | 6 | 2 |
| GUI-Selenium Grid Tests (Chrome) | 39 | 13 |
| GUI-Selenium Grid Tests (Edge) | 39 | 13 |
| GUI-Selenium Grid Tests (Firefox) | 39 | 13 |
| GUI-Selenium Grid Tests (Safari) | 39 | 13 |
| GUI-Selenium Mobile Browser Tests (Chrome) | 24 | 8 |
| GUI-Selenium Responsive Design Tests (Chrome) | 36 | 12 (13 uploaded in DEV, one is a retry) |
| GUI-Selenium Smoke Tests (Chrome) | 24 | 8 |
| GUI-Selenium Smoke Tests - PageObjectGeneratorBrowserTest (Chrome) | 15 | 5 |
| UI-JMeter Load Tests (HTTP) | weekly runs only (1 per environment) | - |
| UI-Locust Load Tests (HTTP) | weekly runs only (1 per environment) | - |
<!-- prettier-ignore-end -->

---

## 🔧 Implementation

All changes are on branch `fix/allure-report-results`.

<!-- prettier-ignore-start -->
| Option | Files | Change |
| -- | -- | -- |
| A | `scripts/ci/add-environment-labels.sh` | Names matching `[n] ...` are rebuilt from the `testMethod` label plus any data-provider arguments |
| B | `.github/workflows/ci.yml`, `.github/workflows/env-fe.yml` | New "Download Grid test results" steps with the pattern `grid-results-*-<env>` and no `merge-multiple`, so each artifact keeps its folder and the browser is detected from the path |
| B | `scripts/ci/prepare-environment-allure-results.sh` | The per-environment report now writes environment and browser markers and runs `add-environment-labels.sh` and `deduplicate-testng-retries.sh`, like the combined report |
| B | `.github/workflows/env-fe.yml` | The per-environment report is generated with `--config allure.config.js`, so its tree is grouped by suite like the combined report |
| B | `scripts/ci/deduplicate-testng-retries.sh` | Exports `RESULTS_DIR` to its Python step. It previously always read `allure-results-combined`, which only worked because the combined report uses that folder name |
| C | `scripts/ci/add-environment-labels.sh` | The data-provider arguments are added to the `historyId` |
| D | `scripts/ci/prepare-be-results.sh` | Calls `scripts/reporting/convert-performance-to-allure.sh`, detects the environment from `be-results-<env>`, clears `target/locust`, `target/jmeter`, and `target/gatling` before each run, and finds JMeter `results/*.jtl` files and Gatling `<simulation>-<timestamp>/` folders in the flat download folder |
| D | `scripts/reporting/convert-performance-to-allure.sh` | One `convert_locust_stats` function reads the `Aggregated` row and adds Total Requests, Failed Requests, Requests/s, and median, average, 95th percentile, and max response times as parameters. They are marked `excluded` so they stay out of the `historyId`. Converts the Locust Web Load Test, names each tool's group from the result name ("Locust Load Tests", "JMeter Load Tests", "Gatling Load Tests", shown with the `API-` or `UI-` prefix and "(HTTP)"), and fixes the metadata helper path |
| D | `.github/workflows/ci.yml` | `determine-schedule-type` treats a run as weekly when `github.event.schedule` is `0 9 * * 0`, so a late-starting Sunday run still runs Gatling, JMeter, and the full Locust tests |
| E | `scripts/ci/add-environment-labels.sh` | Results from a Grid artifact get the suite "GUI-Selenium Grid Tests (Browser)" (browser name in Title Case) and no parent suite |
| F | `scripts/ci/prepare-environment-allure-results.sh` | Converts Cypress, Playwright, Robot Framework, and Vibium output with the combined report's converters |
| G | `scripts/ci/add-environment-labels.sh` | Renames the Smoke, `PageObjectGeneratorBrowserTest`, Mobile, and Responsive groups, adds the "Selenium" prefix and each group's CI browser in parentheses, then adds the layer prefix to every group (`UI-` for the JMeter and Locust Web Load Tests, `API-` for the other load tests, `AI-` for Vibium, `GUI-` for the rest). Load test groups end with "(HTTP)" since they use no browser |
<!-- prettier-ignore-end -->

### Local verification

Using the artifacts from run 50388638595:

- **Combined report**: the Locust CSVs were converted with `prepare-be-results.sh` (as the "Convert BE Results to Allure" job does), then `prepare-combined-allure-results.sh` ran end to end on the same folder layout as `ci.yml`. The merge copies 262 TestNG results (106 before, plus 156 Grid), and deduplication removes 1 (the `testMobileFontLegibility` retry in DEV). The result is **385 results** (325 passed, 60 skipped; 129 DEV, 129 TEST, 127 PROD), matching the Expected Result table. No names start with `[`, and Grid names look like `smokeTestFormInput [FIREFOX] [DEV]`.
- **Per-environment report (DEV)**: `prepare-environment-allure-results.sh` on the same layout as `env-fe.yml` gives **127 results** (107 passed, 20 skipped), with all four converters succeeding.
- **Locust (DEV)**: one result, "Locust: Quick Smoke Test", labeled `dev`, with 144 total requests, 0 failed, and 4.92 requests/s.
- **Weekly BE run (sample files)**: the Dec 6 weekly artifacts have expired (BE results are kept 3 days), so a flat DEV folder was built with the same layout: three Locust CSVs, JMeter `results/api-results.jtl` (one failed sample) and `results/web-results.jtl`, and two Gatling simulation folders. It converts to 7 results, shown in the combined report as "API-Locust Load Tests (HTTP)" (API Load, Comprehensive), "UI-Locust Load Tests (HTTP)" (Web Load), "API-JMeter Load Tests (HTTP)" (API, failed), "UI-JMeter Load Tests (HTTP)" (Web, passed), and "API-Gatling Load Tests (HTTP)" (`apiloadsimulation`, `webloadsimulation`). A TEST folder converted afterwards contains only its own Quick Smoke result.
- Both reports were generated with Allure 3.34.1 and `allure.config.js` and checked in a browser: the groups match the Expected Result table.

### Follow-up (not in scope)

- Gatling results are named from the report folder (`Gatling: apiloadsimulation`), and pass whenever Gatling wrote its `index.html` report. They have no request stats yet, unlike Locust.
- The Pipeline Summary job's "Download Test Results for ... (for accurate counts)" steps in `ci.yml` use the same `*-results-<env>` pattern, so its counts also leave out the Grid results.
- `TestNgAllureResultNames` (added in #352) is meant to fix TestNG names and suites when results are written, but the analyzed run includes it and its results still have `[0]` names and class-name suites, so it is not taking effect in CI. `add-environment-labels.sh` fixes names and groups either way, and its group renames also match the listener's word-form suites ("Mobile Browser Tests"), so the report stays the same if the listener starts working.

---

## 📚 Related Files

- `.github/workflows/ci.yml`: Combined Allure Report job (artifact downloads with `merge-multiple: true`)
- `.github/workflows/env-fe.yml`: per-environment Allure Report job (same download pattern)
- `scripts/ci/merge-allure-results.sh`: environment and browser markers from artifact paths
- `scripts/ci/prepare-environment-allure-results.sh`: per-environment report preparation (markers, conversions, labels, deduplication)
- `scripts/ci/add-environment-labels.sh`: environment and browser labels, test and group names, and `historyId`
- `scripts/ci/deduplicate-testng-retries.sh`: keeps one result per `fullName` + `historyId`
- `pom.xml`: `allure-jupiter` adapter for all JUnit Platform engines, TestNG included
- [Allure Reporting guide](../guides/testing/ALLURE_REPORTING.md)
