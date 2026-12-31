# 📚 Documentation Directory

This directory contains all project documentation and analysis reports for the CJS QA Automation Framework(s).

---

## 📁 Contents

### 📊 Project Analysis
**ANALYSIS.md** - Comprehensive project analysis (moved to PRIVATE/ folder)
- Security assessment
- Infrastructure review
- Code quality evaluation
- Dependency analysis
- Areas for improvement

**ANALYSIS_SUGGESTIONS.md** - 150-Task Roadmap (moved to PRIVATE/ folder)
- Phase 1: Security & Critical Fixes ✅ (30 tasks - COMPLETE)
- Phase 2: Docker & Infrastructure (40 tasks)
- Phase 3: Documentation & Templates (40 tasks)
- Phase 4: Advanced Features (40 tasks)
- Progress: 40/150 tasks complete (27%)

---

### 🔐 Security & Implementation

**ANALYSIS_PS_RESULTS.md** - Password Migration Results (moved to PRIVATE/ folder)
- 43 secrets migrated to Google Cloud Secret Manager
- Secret creation verification
- Security improvements
- Migration statistics

**INTEGRATION_COMPLETE.md** - Secret Manager Integration Guide (moved to PRIVATE/ folder)
- How Google Cloud Secret Manager works
- EPasswords enum architecture
- SecureConfig utility usage
- Testing instructions
- Security best practices
- Complete implementation reference

**COMMIT_SAFETY_REPORT.md** - Safety Analysis (archived)
- Git commit safety verification
- .gitignore protection rules
- Sensitive file checklist
- Commit readiness report

---

### ✅ Quick Wins & Milestones

**20251108_QUICK_WINS_COMPLETE.md** - Quick Wins Summary (archived)
- 10 quick wins implemented and tested
- Maven wrapper, EditorConfig, Git attributes
- GitHub templates, Pre-commit hooks
- Code of Conduct, License, Scripts

**ALL_QUICK_WINS_SUMMARY.md** - Comprehensive Summary (archived)
- Detailed breakdown of all 10 quick wins
- Before/After comparison
- Testing results
- Benefits and impact

---

### 🚀 Next Steps

**20251108_NEXT_STEPS.md** - Action Guide (archived)
- Immediate next steps
- Quick action items
- Prioritized recommendations
- How to use the roadmap

---

## 🎯 Quick Reference

### For New Team Members
1. Start with **[README.md](../README.md)** (root) for project overview
2. Read **INTEGRATION_COMPLETE.md** (moved to PRIVATE/ folder) for Google Cloud setup
3. Review **NAVIGATION.md** for documentation structure

### For Developers
1. **ANALYSIS_SUGGESTIONS.md** (moved to PRIVATE/ folder) - Full roadmap
2. **NAVIGATION.md** - Documentation navigation guide
3. **ANALYSIS.md** (moved to PRIVATE/ folder) - Technical deep dive

### For Security/DevOps
1. **INTEGRATION_COMPLETE.md** (moved to PRIVATE/ folder) - Secret Manager architecture
2. **ANALYSIS_PS_RESULTS.md** (moved to PRIVATE/ folder) - Migration results
3. **NAVIGATION.md** - Documentation structure

---

## 📈 Document History

**Last Updated**: December 30, 2026

### December 30, 2026
- ✅ **Playwright `ws` and `minimatch` overrides** — `ws` **^7.5.16** (Dependabot **#381**) and `minimatch` **^11.0.31** (Dependabot **#377**). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### December 18, 2026
- ✅ **Latest-everything refresh** — Java **25**, Node **26 LTS**, Python **3.14**, Maven **3.10.3**; Cypress **16.6.0**, Vitest **5.1.2**, jest-dom **8.0.0**, jsdom **31.3.0**, Hibernate **7.4.18**, Cucumber **8.1.0**, REST Assured **7.0.1**, Checkstyle **14.5.0**, Appium **11.1.0**, HtmlUnit **5.10.0**, POI **6.0.1**, Spotless **3.12.0**, DBUnit **3.5.4**, Allure Java **3.2.0**, Selenium/Grid **4.55.0**, Gatling **3.17.0**, Allure3 CLI **3.34.1**, UCanAccess **5.4.0**, TypeScript **7.1.2**, and GitHub Actions majors. The frontend runs TS 7 `tsc` side-by-side with the TS 6 API that ESLint needs. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Surefire 3.7.0 and re-enabled suites** — TestNG suite XMLs replaced by `@Suite` classes in `com.cjs.qa.suites`; the smoke, grid, CI and Selenide suites run real tests again after running 0 since January. See [Surefire Suite Scoping](guides/infrastructure/SUREFIRE_SUITE_SCOPING.md) and [Test Suites Reference](guides/testing/TEST_SUITES_REFERENCE.md).
- ✅ **Grid tests run the requested browser** — `GridBrowser` builds Chrome, Firefox, or Edge options from `-Dbrowser`, so the firefox and edge `grid-tests` jobs stop running Chrome; local `firefox-node` and real Edge (`edge-node`) enabled. See [Test Suites Reference](guides/testing/TEST_SUITES_REFERENCE.md).
- ✅ **Safari Grid tests** — `scripts/services/start-safari-node.sh` runs Safari on a Mac (as a Docker hub node or a Safari-only Grid). In CI, each environment's `Test FE` stage runs `Grid Tests - safari` on an Intel macOS runner in parallel with the other tests, one test class at a time, without failing the environment gate; `GridBrowser` retries a Safari session up to 3 times when `safaridriver` refuses it. See [Docker guide](guides/infrastructure/DOCKER.md#safari-macos-host).
- ✅ **Java suites visible in the Allure report again** — the report tree now groups by suite instead of Allure Java 3.x's package-based `titlePath`, so Selenide, Smoke, Grid, Mobile, and Responsive no longer hide under `com > cjs > qa`. See [Allure Reporting](guides/testing/ALLURE_REPORTING.md#report-tree-grouping).
- ✅ **Prod database delete triggers** — the prod SQLite database was missing the four delete-cascade triggers (`docs/new_app/DELETE_TRIGGERS.sql`) that dev and test have, so deleting an application with a linked contact returned HTTP 500 in prod. Applied; all four `data/core` databases now share one schema, checked by `backend/tests/test_environment_database_schemas.py`, which the CI `python-unit-tests` job runs along with the rest of `backend/tests` and `data/core/tests`. See [Delete Behavior](new_app/DELETE_BEHAVIOR.md).
- ✅ **Maven wrapper download retries** — `run-maven-tests.sh` retries `./mvnw` when Maven Central rejects the Maven download (HTTP 429). See [CI Troubleshooting](guides/troubleshooting/CI_TROUBLESHOOTING.md).
- ✅ **Readable, complete Allure results** — `TestNgAllureResultNames` restores TestNG names, suites, and retry grouping; the CI combine step keeps Grid browsers and environments separate. See [Allure Reporting](guides/testing/ALLURE_REPORTING.md).
- ✅ **CI resilience** — Longer Maven Central 429 retries, a Maven cache that survives `pom.xml` changes, a cached Maven Wrapper distribution, and no GitHub Pages deploy when an environment was skipped. See [CI Troubleshooting](guides/troubleshooting/CI_TROUBLESHOOTING.md).
- ✅ **Complete Maven cache for test jobs** — Only Build & Compile saves the Maven repository cache (after a warm-up test run); every other job only restores it, so test jobs no longer download build plugins from Maven Central. See [CI Troubleshooting](guides/troubleshooting/CI_TROUBLESHOOTING.md).
- ✅ **Playwright integration tests re-enabled** — 9 tests rewritten for the two-step wizard on the shared page objects; they also exposed (and this fixes) six Next.js 16 `[id]` pages that always showed "not found". See [Integration Testing](guides/testing/INTEGRATION_TESTING.md).

### December 11, 2026
- ✅ **Dependabot #365 (`css-what`)** — Playwright override **`^8.1.0`** (lock **8.1.0**) for GHSA-4x64-245j-54h4 / CVE-2026-141401. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Playwright 1.66.0** — `@playwright/test` **^1.65.2 → ^1.66.0** (lock **1.66.0**). Artillery still vendors **1.62.1**. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### December 6, 2026
- ✅ **Batch 5 Allure CLI refresh** — Allure3 CLI **3.33.0** remains the configured default; Allure2 CLI **2.46.2** stays available via `allure.reportVersion` **2**. Allure2 Java libraries stay **2.35.6**. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Batch 4 Python pins and floors** — Locust **2.48.0**, numpy **2.5.5**, pandas **3.1.2**, FastAPI **>=0.165.2**, plus uvicorn / pydantic / httpx / black / ruff floors. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Batch 3 npm override floors** — brace-expansion **^5.1.2**, postcss **^8.5.34**, js-yaml **^5.5.1**, uuid **^14.0.3**, undici **^7.30.5**, `@babel/core` **^8.1.5**, flatted **>=3.6.1**, sharp **^0.35.6**. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Batch 2 Node toolchain refresh** — Next / `eslint-config-next` **16.5.0**, Vibium **26.11.16**, Vite **8.4.1**, `@types/node` **26.6.11**, plus related frontend patches. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Batch 1 Maven / Grid refresh** — Selenium/Grid **4.54.0**, Selenide **7.19.3**, Gatling **3.16.1**, Maven wrapper **3.9.16**, plus related Maven patches. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Dependabot #350 / #359 / #360 (`cross-spawn`)** — Cypress override **`^7.1.2`** (lock **7.1.2**). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Dependabot #357 (`minimatch`)** — Frontend override **`^11.0.10`** (lock **11.0.10**). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **`ws` GHSA-37g9-w4hg-h9qr** — Cypress/Playwright **7.5.14**; Playwright engine.io-client **8.23.1**. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Version-doc sync** — VERSION_TRACKING / VERSION_MONITORING now match live pins after Dependabot **#335–#342**, including TestNG resolved **7.12.0**, org.json **20260719**, vibium `ws` **8.23.1**, and current-vs-latest `[⚠️]` rows.

### December 1, 2026
- ✅ **Playwright 1.65.2** — `@playwright/test` **^1.65.1 → ^1.65.2** (lock **1.65.2**). Artillery still vendors **1.62.1**. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### November 4, 2026
- ✅ **Dependabot #345 / #346 (`minimatch`)** — Override **`^11.0.1`** (lock **11.0.4**) in frontend and playwright for GHSA-g3hv-75wg-m249. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Dependabot security refresh** — Guava **33.7.2-jre**, OpenTelemetry **1.67.0**, frontend Vitest **4.1.12** + **`undici` ^7.30.1**, Cypress **`qs` 6.16.1**. Clears **#315** / **#317** / **#320** / **#328** / **#330–#333** / **#342** / **#343**. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### October 14, 2026
- ✅ **Comprehensive stable refresh (2026-11-14)** — Selenium/Selenide **4.52.0 / 7.19.1**, Next/React **16.4.6 / 19.3.1**, Playwright **1.65.1**, Cypress **15.21.2**, Jackson **3.3.0**, Locust **2.47.0**. Deferred majors unchanged. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Playwright 1.64.1** — `@playwright/test` **^1.63.0 → ^1.64.1**. Dependabot **#291** (`http-cache-semantics` **4.3.0** in playwright) and **#300** (`source-map-js` **1.2.2** in frontend). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### August 13, 2026
- ✅ **Dependabot #241 (`httpcore5`)** — Pin Apache HttpCore 5 to **5.4.3** and bump HttpClient 5 **5.6.1 → 5.6.3** (CVE-2026-54399). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### September 29, 2026
- ✅ **Dependabot #266 (`js-yaml`)** — Playwright override **^5.4.1** (lock **5.4.2**) clears GHSA-r3ph-w7gj-g6xm. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Dependabot #250 / #259 / #268–#275** — Removed legacy Grid 1.x Maven JARs (FreeMarker **#259**); frontend **`undici` ^7.30.0** (#268–#275); Playwright **`csv-parse` ^7.0.3** (#250); **`brace-expansion` ^5.0.12**; stable bumps (Next **16.3.7**, React **19.3.0**, Playwright **1.63.0**, Vite **8.3.1**). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md) and [SELENIUM_GRID.md](guides/infrastructure/SELENIUM_GRID.md).
- ✅ **Comprehensive stable refresh** — Selenium/Selenide **4.49.0 / 7.18.2**, Grid CI default **4.49.0**, JSoup **1.23.2**, Netty **4.2.18**, WebDriverManager **6.4.0**, Cypress **15.21.1**, Vibium **26.8.21**, frontend ESLint **10.11** / `@types/node` **26.6.3** / sharp **0.35.5**, `qs` **6.16.0** override (Cypress). Local compose pinned to **`selenium/*:4.49.0`** (replaces `seleniarm:latest`). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### August 8, 2026
- ✅ **Dependabot #238 (`nanoid`)** — Override **^3.3.17** (lock **3.3.18**) in frontend, playwright, and vibium (CVE-2026-67213). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Version docs sync** — Aligned living docs with repo pins (JSoup **1.23.1**, Allure2 Java **2.35.3**, vibium `postcss` lock **8.5.25**, npm overrides including `nanoid`).

### July 26, 2026
- ✅ **Dependabot npm security overrides** — `brace-expansion` **^5.0.8**, `postcss` **^8.5.18**, Playwright `js-yaml` **^5.2.2**, frontend `sharp` **^0.35.3**. Clears Dependabot #208/#209/#211/#222/#224. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).

### July 19, 2026
- ✅ **Deferred major dependency bumps** — `@types/node` **26.1.1**, Jackson 2.x **2.22.1**, Hibernate **6.6.54.Final** (Jakarta; Dependabot #93), `js-yaml` **5.2.2**, `@babel/core` **8.0.1**, mypy **2.3.0**, structlog **26.1.0**. TypeScript stays **6.0.3** (TS 7 breaks Next 16 / eslint-config-next). See [VERSION_TRACKING.md](process/VERSION_TRACKING.md).
- ✅ **Safe dependency bump + mobile tearDown fix** — Selenium **4.49.0**, Jackson **3.2.1**, Next **16.2.11**, Cypress **15.18.1**, Playwright **1.61.1**, and related pins; `MobileBrowserTests` ThreadLocal driver.
- ✅ **Security / dependency doc refresh** — Aligned living docs with PRs #282–#284 and the July bumps; Dockerfile **npm@11**.

### April 6, 2026
- ✅ **Comprehensive stable dependency bump** — Maven, npm, Python, CI Selenium default, and regenerated lockfiles. See [VERSION_TRACKING.md](process/VERSION_TRACKING.md) Update History **2026-04-06 (comprehensive stable bump)** and root [README.md](../README.md) “Recent Improvements”. Includes Dependabot-aligned pins (e.g. Jackson **3.1.1**, Vite **8.0.5**).
- ✅ **Documentation** — Root README badges/tables and `config/` / `xml/` paths; `VERSION_TRACKING.md`, `VERSION_MONITORING.md`, Selenium Grid / Docker / CI troubleshooting / Allure guides; `scripts/quality/validate-dependency-versions.sh`; JavaDoc examples in `GridTestUtils` / `SeleniumGridVersionValidator`; `frontend/README.md` (TypeScript 6, Vitest 4.1.x, Node 20).
- ✅ **Setup guides** — [QUICK_START.md](QUICK_START.md), [LOCAL_DEVELOPMENT.md](guides/setup/LOCAL_DEVELOPMENT.md), [NAVIGATION.md](NAVIGATION.md), [SECURITY.md](process/SECURITY.md), [frontend/README.md](../frontend/README.md), [backend/README.md](../backend/README.md): last-updated dates and prerequisites aligned with Node 20 / Python 3.13; local structure uses `data/core/`.

### January 16, 2026
- ✅ **Quick Wins Analysis - All Items Completed** (Items 1.1-6.1)
  - **Item 1.1**: Removed legacy/unused files (`__ini__.py`, `travis.yml`, `extract-useless-parens.sh`, `useless-parens-batch4.txt`)
  - **Item 1.2**: Cleaned up `scripts/temp/` directory (archived 13 scripts, deleted duplicate, added headers to 3 kept scripts)
  - **Item 2.1**: Enhanced deprecated API documentation (3 files updated with improved comments)
  - **Item 2.2**: Reduced @SuppressWarnings from 31 to 27, fixed 2 bugs, documented all remaining suppressions (15 files updated)
  - **Item 2.3**: Verified no PMD UselessParentheses violations (already complete)
  - **Item 3.1**: Updated documentation dates in `docs/NAVIGATION.md` and `docs/README.md`
  - **Item 3.2**: Validated all documentation links (79 markdown files, all links valid)
  - **Item 4.1**: Removed legacy `ports.json` file (January 17, 2026) - all code now uses `environments.json` with hardcoded fallback
  - **Item 5.1**: Resolved Maven project configuration warning (IDE-specific, user action required)
  - **Item 5.2**: Updated 7 dependency versions (patch/minor updates, no breaking changes)
  - **Item 6.1**: Added comprehensive headers to 51 scripts (Purpose, Usage, Parameters, Examples, Dependencies, Output, Notes, Last Updated)
- ✅ Repository improvements completed (Items #1-8)
  - Removed hardcoded fallback values from configuration scripts
  - Consolidated test utility implementations
  - Extracted common functions from service start scripts
  - Audited and removed hardcoded URLs/ports from test files
  - Documented configuration priority order
  - Reviewed and consolidated duplicate configuration files
  - Organized scripts into subdirectories (32 scripts moved)
- ✅ Folder cleanup completed
  - Moved `/Configurations` contents to `/config/` (41+ references updated)
  - Renamed `/XML` → `xml/` (28 references updated)
  - Renamed `/Data` → `data/` and subdirectories to lowercase (27+ references updated)
  - Renamed `/src/test/resources/DataSets` → `datasets/` (19 references updated)
  - Renamed `/src/test/resources/TableDef` → `tabledef/` (2 references updated)
  - Deleted `/src/test/resources/Drivers` (legacy, WebDriverManager used now)
  - All directories now use lowercase naming convention
- ✅ Docker pull timeout fix implemented
  - Added pre-pull step with retry logic for grid-tests job
  - 3 retry attempts with exponential backoff (2s, 4s)
  - 2-minute timeout for fast failure
  - Addresses Docker Hub timeout errors in Chrome Grid Tests
- ✅ All high and medium priority improvements completed
- ✅ Script organization: 32 scripts moved, 60+ references updated

### November 8, 2025
- ✅ All security documentation complete
- ✅ Google Cloud Secret Manager integration documented
- ✅ Quick Wins implementation summary
- ✅ 150-task roadmap created
- ✅ Progress tracking active (40/150 tasks)

---

## 🔍 Document Status

<!-- prettier-ignore-start -->
| Document | Status | Last Updated |
| -- | -- | -- |
| ANALYSIS.md | ✅ Complete | Nov 8, 2025 |
| ANALYSIS_SUGGESTIONS.md | 🔄 Active | Nov 8, 2025 |
| ANALYSIS_PS_RESULTS.md | ✅ Complete | Nov 8, 2025 |
| INTEGRATION_COMPLETE.md | ✅ Complete (moved to PRIVATE/) | Nov 8, 2025 |
| 20251108_QUICK_WINS_COMPLETE.md | ✅ Complete | Nov 8, 2025 |
| 20251108_ALL_QUICK_WINS_SUMMARY.md | ✅ Complete | Nov 8, 2025 |
| COMMIT_SAFETY_REPORT.md | ✅ Complete | Nov 8, 2025 |
| 20251108_NEXT_STEPS.md | ✅ Complete | Nov 8, 2025 |
| CODE_OF_CONDUCT.md | ✅ Complete | Nov 8, 2025 |
<!-- prettier-ignore-end -->

---

## 💡 How to Use This Documentation

### Reading Order (Recommended)

**First Time Setup**:
1. [Root README.md](../README.md) - Project overview
2. INTEGRATION_COMPLETE.md (moved to PRIVATE/ folder) - Google Cloud setup
3. [NAVIGATION.md](NAVIGATION.md) - Documentation navigation

**Understanding the Project**:
1. ANALYSIS.md (moved to PRIVATE/ folder) - What we have
2. ANALYSIS_SUGGESTIONS.md (moved to PRIVATE/ folder) - Where we're going
3. [NAVIGATION.md](NAVIGATION.md) - Documentation overview

**Technical Deep Dive**:
1. INTEGRATION_COMPLETE.md (moved to PRIVATE/ folder) - Security architecture
2. ANALYSIS_PS_RESULTS.md (moved to PRIVATE/ folder) - Migration details
3. ANALYSIS.md (moved to PRIVATE/ folder) - Full technical analysis

---

## 📝 Contributing to Documentation

When adding new documentation:
1. Place it in this `/docs` directory
2. Update this README with a link and description
3. Follow markdown formatting guidelines (.editorconfig)
4. Update the Document Status table
5. Keep documents focused and actionable

---

## 🔗 Related Files

### Configuration Docs
- [xml/README.md](../xml/README.md) - XML configuration guide
- [config/README.md](../config/README.md) - Environment setup (includes XML configuration)
- [scripts/README.md](../scripts/README.md) - Helper scripts guide

### Root Files
- [README.md](../README.md) - Main project README
- Change history is tracked in git commits and PRs
- [LICENSE](../LICENSE) - MIT License
- [.editorconfig](../.editorconfig) - Code style rules
- [.pre-commit-config.yaml](../.pre-commit-config.yaml) - Quality hooks

---

## 🎓 Additional Resources

### External Documentation
- [Selenium WebDriver Docs](https://www.selenium.dev/documentation/)
- [Cucumber BDD Docs](https://cucumber.io/docs)
- [Google Cloud Secret Manager](https://cloud.google.com/secret-manager/docs)
- [Maven User Guide](https://maven.apache.org/users/)
- [JUnit 6 Documentation](https://docs.junit.org/6.0.2/user-guide/index.html)

### Internal Resources
- Jenkins CI: http://cscharer-laptop:8080/
- Company Website: http://www.cjsconsulting.com

---

<div align="center">

**Need help?** Check [NAVIGATION.md](NAVIGATION.md) or open a GitHub issue!

</div>
