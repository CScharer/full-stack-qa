# Version Tracking & Update Schedule

**Date Created**: 2025-12-20  
**Status**: 📋 Living Document  
**Purpose**: Track dependency versions and schedule periodic updates  
**Update Frequency**: Monthly review recommended

> **💡 Automation**: Version validation is now automated via `scripts/quality/validate-dependency-versions.sh` and CI/CD job `validate-dependency-versions` (see `.github/workflows/ci.yml`). This helps prevent version drift and ensures versions are aligned across the project.
> 
> **✅ Pre-Push Validation**: Pre-push version validation is now implemented! The pre-push hook automatically validates Selenium versions before code is pushed. See [Selenium Grid Configuration Guide](../guides/infrastructure/SELENIUM_GRID.md) for details.

### 🔑 Status Legend
- `[✅]` = Completed / Verified / Current
- `[❌]` = Not Started / Needs Action / Failed
- `[🔍]` = In Progress / Under Investigation / Needs Review
- `[⚠️]` = Warning / Critical Issue / Update Available
- `[⏳]` = Pending / Waiting
- `[⏭️]` = Skipped (with justification)
- `[🔒]` = Locked (Do not update without approval)

---

## 🎯 Purpose

This living document serves as a centralized tracking system for all dependency versions across the repository. It should be reviewed and updated periodically (recommended: monthly) to:
- Identify available updates
- Track version changes over time
- Plan update schedules
- Document breaking changes and compatibility notes
- Maintain security posture

---

## 📅 Update Schedule

### Automated Dependency Management

**✅ Dependabot Fully Configured** (as of 2025-12-31)

All dependency ecosystems are now managed via **Dependabot**:
- **npm** (4 projects): cypress, frontend, vibium, playwright
- **Python/pip** (3 projects): backend, performance, test-data
- **Maven** (Java dependencies)
- **GitHub Actions** (workflow updates)
- **Docker** (container base images)

**Schedule**: Weekly checks (Sundays at 14:00 UTC = 08:00 CST / 09:00 CDT)

**Auto-merge**: Security updates automatically merged after CI/CD passes

**Monthly Audits**: Comprehensive dependency review on first day of each month

### Recommended Review Frequency
- **Automated**: Dependabot creates PRs for available updates (weekly)
- **Monthly**: Review Dependabot PRs and monthly audit reports
- **As needed**: Security patches (auto-merged if CI/CD passes)
- **Quarterly**: Review major version updates (manual review required)

### Last Review Dates
- **Initial Creation**: 2025-12-20
- **Last Review**: 2026-12-23 (Cypress **16.7.0**; registry re-check of every pin)
- **Latest Stable Versions Check**: 2026-12-23 (Maven Central, npm, PyPI, Docker Hub `selenium/*`, GitHub Actions releases)
- **Next Review**: 2027-01-01 (recommended)

### Stable vs. latest

All tracked dependencies are on **stable builds** and suitable for production. Not every dependency is at the **absolute latest** stable release; some have newer patch or minor versions available. That is intentional: the project prioritizes stability and security fixes, and applies non-critical updates during scheduled reviews or via Dependabot PRs.

- **Stable** = Current versions are supported, non-EOL, and (where applicable) security-patched.
- **Latest** = Newest stable release on the registry; may be one or more patch/minor versions ahead.

When in doubt, run `npm outdated`, `./mvnw versions:display-dependency-updates`, or `pip list --outdated` in the relevant project and compare with the "Latest Stable" column and the list below.

> **Note**: `npm outdated` hides releases whose `engines.node` excludes the Node version you run it with. Cypress 16, Vitest 5, and jsdom 31 support Node 22 / 24 / 26+ only, so running it on an odd-numbered Node (for example 25) reports their older majors as "Latest". Use Node 26 LTS, or confirm with `npm view <pkg> version`.



### Known available updates

As of **2026-12-30** (live pins vs registry latest). `[⚠️]` in the tables below means a newer stable exists.

The **2026-12-18** refreshes adopted every former deferred major, including TypeScript **7** and Surefire **3.7.0** (see the 2026-12-18 update-history entries). The override rows below are not version holds: each override is on the newest release of the major that its parent package declares. Forcing a newer major would put Artillery, Cypress, PostCSS, or ESLint on a dependency range they do not declare.

All patch and minor updates found by the 2026-12-23 registry check were applied the same day (see the 2026-12-23 update-history entry). Nothing is behind except the parent-bound items below.

**Parent-bound pins and overrides**

<!-- prettier-ignore-start -->
| Dependency | Current | Latest available | Notes |
| -- | -- | -- | -- |
| netty-tcnative | 2.0.86.Final | 2.0.87.Final | Managed by the Netty **4.2.22** BOM; follow Netty's pin |
| joi (override) | ^17.13.9 | 18.3.2 | Artillery requires the **17.x** API |
| nanoid (override) | ^3.3.20 | 6.0.2 | PostCSS requires **3.x** |
| cross-spawn | 7.1.2 | 8.0.0 | Cypress / Next transitive ranges require **7.x** |
| ws (override) | ^7.5.16 | 8.23.4 | Cypress / Artillery transitive ranges require **7.x** |
| htmlparser2 / css-select (Playwright, via Artillery → cheerio) | 10.1.0 / 5.2.2 | 12.0.0 / 7.0.0 | Cheerio **1.2.0** and cheerio-select **2.1.0** (both latest) require these lines. `domutils` is overridden to **4.1.2** for its advisories; see Security Vulnerabilities |
| Scala | 2.13.18 | 3.x | Gatling uses the Scala **2.13** line |
<!-- prettier-ignore-end -->


---

## 📦 Java/Maven Dependencies (pom.xml)

> **💡 Checking Latest Stable Versions**: To verify the latest stable versions for Maven dependencies, use:
> - `./mvnw versions:display-dependency-updates` (shows all available updates)
> - Check [Maven Central](https://search.maven.org/) for specific packages
> - Review Dependabot PRs for automated update suggestions
> - The "Latest Stable" column indicates the newest stable version available (may differ from Current Version if updates are available)

### Core Testing Frameworks

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Selenium | 4.55.0 | 4.55.0 | [✅] | 2026-12-18 | Aligned with `env-fe.yml` Grid images; legacy Grid 1.x JARs removed |
| Selenide | 7.19.4 | 7.19.4 | [✅] | 2026-12-23 | Current stable |
| TestNG | 7.12.0 | 7.12.0 | [✅] | 2026-12-18 | Resolved via `cucumber-testng` **8.1.0** |
| JUnit | 6.1.3 | 6.1.3 | [✅] | 2026-12-18 | Latest stable; **6.2.0-M1** is a milestone. `junit-platform-suite` (same version) added for the CI suite classes |
| Cucumber | 8.1.0 | 8.1.0 | [✅] | 2026-12-18 | Major bump from **7.34.9**; no code changes needed |
| REST Assured | 7.0.1 | 7.0.1 | [✅] | 2026-12-18 | Major bump; `json-path` artifact renamed to `json-path-gpath` |
| Allure3 CLI | 3.34.1 | 3.34.1 | [✅] | 2026-12-18 | Configured default in `config/environments.json` |
| Allure2 CLI | 2.46.2 | 2.46.2 | [✅] | 2026-12-06 | Switchable via `allure.reportVersion` **2**; also `allure-commandline.version` for `allure-maven` |
| Allure Java | 3.2.0 | 3.2.0 | [✅] | 2026-12-18 | Major bump; `allure-junit5` → `allure-jupiter`, `Allure.addAttachment` → `Allure.attachment`. `allure-testng` removed: `allure-jupiter` reports TestNG too under Surefire 3.6+ |
| allure-maven | 3.2.1 | 3.2.1 | [✅] | 2026-12-23 | `reportVersion` uses `allure-commandline.version` |
<!-- prettier-ignore-end -->

### Build & Tools

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Maven | 3.10.3 | 3.10.3 | [✅] | 2026-12-18 | Wrapper/badge/Docker build image; Maven **4** is RC |
| Java | 25 | 25 (LTS) | [✅] | 2026-12-18 | `java.version` / CI `JAVA_VERSION` / Docker `eclipse-temurin:25` |
| Maven Compiler Plugin | 3.16.0 | 3.16.0 | [✅] | 2026-11-14 | Latest stable; **4.0.0-beta-5** skipped |
| Maven Surefire Plugin | 3.7.0 | 3.7.0 | [✅] | 2026-12-18 | Unified JUnit Platform provider; TestNG via auto-added `testng-engine` **1.1.0**. CI suites are `@Suite` classes in `com.cjs.qa.suites` |
| exec-maven-plugin | 3.8.0 | 3.8.0 | [✅] | 2026-12-18 | `robot` profile |
| Maven Checkstyle Plugin | 3.6.0 | 3.6.0 | [✅] | 2025-12-25 | Current |
| Checkstyle Tool | 14.5.0 | 14.5.0 | [✅] | 2026-12-18 | Major bump; same 6 pre-existing warnings as 13.x |
| Spotless Maven Plugin | 3.12.0 | 3.12.0 | [✅] | 2026-12-18 | Major bump |
| SpotBugs | 4.10.5 | 4.10.5 | [✅] | 2026-11-14 | Current stable |
| PMD | 3.28.0 | 3.28.0 | [✅] | 2026-07-19 | maven-pmd-plugin |
<!-- prettier-ignore-end -->

### Performance Testing

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Gatling | 3.17.0 | 3.17.0 | [✅] | 2026-12-18 | With gatling-maven-plugin **4.23.0**; simulations moved from `assertions` to `slos`. scala-maven-plugin **4.10.2** |
| JMeter | 5.6.3 | 5.6.3 | [✅] | 2025-12-25 | Current |
| Scala | 2.13.18 | 2.13.18 | [✅] | 2025-12-19 | Latest **2.13.x**; Scala **3.x** is a separate line |
<!-- prettier-ignore-end -->

### Utilities & Libraries

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| WebDriverManager | 6.4.1 | 6.4.1 | [✅] | 2026-12-06 | Current stable |
| Log4j 2 | 2.26.1 | 2.26.1 | [✅] | 2026-07-19 | `log4j2.version`; latest **2.x**. Log4j **3** is beta |
| Logback Core | 1.6.10 | 1.6.10 | [✅] | 2026-12-18 | Overrides Gatling transitive line |
| Jackson Databind (3.x) | 3.3.1 | 3.3.1 | [✅] | 2026-12-18 | `jackson.version`; tools.jackson.core jackson-databind |
| Jackson Core (2.x) | 2.23.1 | 2.23.1 | [✅] | 2026-12-18 | `jackson2.version` |
| Jackson Databind (2.x) | 2.23.1 | 2.23.1 | [✅] | 2026-12-18 | Explicit com.fasterxml pin |
| Jackson Annotations | 2.23 | 2.23 | [✅] | 2026-11-14 | Latest **2.x**; **3.0-rc5** skipped |
| Netty BOM | 4.2.22.Final | 4.2.22.Final | [✅] | 2026-12-18 | `netty-codec-http.version` / netty-bom import |
| Hibernate | 7.4.18.Final | 7.4.18.Final | [✅] | 2026-12-18 | Major bump with `jakarta.persistence-api` **3.2.0** (**8.0.0.CR2** is a release candidate) |
| Apache POI | 6.0.1 | 6.0.1 | [✅] | 2026-12-18 | Major bump; compiles without changes |
| DBUnit | 3.5.4 | 3.5.4 | [✅] | 2026-12-18 | Major bump; compiles without changes |
| UCanAccess | 5.4.0 | 5.4.0 | [✅] | 2026-12-18 | Coordinates moved to `io.github.spannm:ucanaccess` (brings `io.github.spannm:jackcess` **5.2.0**) |
| Jackcess | 5.0.4 | 5.0.4 | [✅] | 2026-12-18 | `com.healthmarketscience.jackcess`; separate package from the spannm fork |
| SQLite JDBC | 3.55.0.0 | 3.55.0.0 | [✅] | 2026-12-18 | `sqlite-jdbc.version` |
| H2 | 2.6.260 | 2.6.260 | [✅] | 2026-12-23 | `h2.version`; the H2 demo tests are `@Disabled`, so only compilation covers this bump |
| Sauce REST | 3.2.0 | 3.2.0 | [✅] | 2026-12-18 | Major bump; compiles without changes |
| Rhino | 1.9.3 | 1.9.3 | [✅] | 2026-12-18 | `rhino.version` |
| Joda-Time | 2.15.2 | 2.15.2 | [✅] | 2026-12-18 | `joda-time.version` |
| plexus-utils | 4.3.0 | 4.3.0 | [✅] | 2026-12-18 | `plexus-utils.version` |
| MSSQL JDBC | 13.6.3.jre11 | 13.6.3.jre11 | [✅] | 2026-12-06 | Current **13.x**; **14.x** preview skipped |
| PostgreSQL JDBC | 42.7.15 | 42.7.15 | [✅] | 2026-12-06 | Explicit pin in pom.xml |
| JSoup | 1.24.1 | 1.24.1 | [✅] | 2026-11-14 | Current stable |
| Apache HttpClient 5 | 5.7 | 5.7 | [✅] | 2026-12-18 | `httpclient5.version` |
| Apache HttpCore 5 | 5.5.1 | 5.5.1 | [✅] | 2026-12-18 | `httpcore5.version`; current stable |
| HtmlUnit | 5.10.0 | 5.10.0 | [✅] | 2026-12-18 | Major bump; matches `htmlunit3-driver` **4.55.0** (built on HtmlUnit **5.10.0**) |
| Appium Java Client | 11.1.0 | 11.1.0 | [✅] | 2026-12-18 | Major bump; Selenium range `[4.50.0, 5.0)` |
| Google Cloud Secret Manager | 2.106.0 | 2.106.0 | [✅] | 2026-12-18 | Transitives now resolve on Maven Central |
| Guava | 33.8.0-jre | 33.8.0-jre | [✅] | 2026-11-14 | Current stable |
| OpenTelemetry | 1.69.1 | 1.69.1 | [✅] | 2026-12-18 | `opentelemetry.version` BOM |
| ByteBuddy | 1.18.17 | 1.18.17 | [✅] | 2026-11-14 | Current stable (`-jdk5` build skipped) |
| Cucumber Reporting | 5.12.1 | 5.12.1 | [✅] | 2026-11-14 | Current stable |
| org.json | 20261213 | 20261213 | [✅] | 2026-12-18 | Current date stamp |
| Mockito | 5.25.0 | 5.25.0 | [✅] | 2026-12-06 | `mockito-core.version` |
<!-- prettier-ignore-end -->

---

## 📦 Node.js Dependencies

> **💡 Checking Latest Stable Versions**: To verify the latest stable versions for npm dependencies, use:
> - `npm outdated` (run in each project directory: cypress, playwright, vibium, frontend)
> - Check [npm registry](https://www.npmjs.com/) for specific packages
> - Review Dependabot PRs for automated update suggestions
> - The "Latest Stable" column indicates the newest stable version available (may differ from Current Version if updates are available)

### Cypress Project (cypress/package.json)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Cypress | ^16.7.0 | 16.7.0 | [✅] | 2026-12-23 | Lock **16.7.0**. The 16.x major moved `Cypress.env()` → `Cypress.expose()` (config copies `BACKEND_URL` / `ENVIRONMENT` into `expose`) and `cy.exec()` → `cy.task('queryJobSearchSites')`. Requires Node 22 / 24 / 26+ |
| TypeScript | ^7.1.2 | 7.1.2 | [✅] | 2026-12-18 | Native TS 7 `tsc`; `tsc --noEmit` clean |
| @types/node | ^26.6.12 | 26.6.12 | [✅] | 2026-12-18 | Current stable |
| qs (override) | 6.17.2 | 6.17.2 | [✅] | 2026-12-23 | Security override (exact pin) |
| lodash (override) | ^4.17.24 | 4.18.1 | [✅] | 2026-04-04 | Lock resolves **4.18.1** |
| form-data (override) | ^4.0.6 | 4.0.7 | [✅] | 2026-07-19 | Dependabot #170; lock **4.0.7** |
| uuid (override) | ^14.0.3 | 14.0.3 | [✅] | 2026-12-06 | Transitive hardening; lock may omit unused copies |
| yauzl (override) | >=3.2.1 | 3.4.0 | [✅] | 2026-07-19 | Security override (lock 3.4.0) |
| brace-expansion (override) | ^5.1.2 | 5.1.6 | [✅] | 2026-12-06 | Security override; lock may omit unused copies |
| cross-spawn (override) | ^7.1.2 | 8.0.0 | [✅] | 2026-12-06 | Lock **7.1.2**; stay on **7.x**. Clears Dependabot **#350** / **#359** / **#360** |
| ws (override) | ^7.5.16 | 7.5.16 | [✅] | 2026-12-30 | Lock **7.5.16** (latest **7.x**); GHSA-25qv-j4h4-x525. `chrome-remote-interface` requires **^7.2.0**. Latest overall is **8.23.4** |
<!-- prettier-ignore-end -->

### Playwright Project (playwright/package.json)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Playwright | ^1.66.1 | 1.66.1 | [✅] | 2026-12-18 | Current stable; lock resolves **1.66.1**. Artillery still vendors **1.62.1** |
| Artillery | ^2.0.34 | 2.0.34 | [✅] | 2026-09-29 | Current stable on npm; requires Node **>=22.18.0** (package `engines` raised to match) |
| lodash (override) | ^4.17.24 | 4.18.1 | [✅] | 2026-04-04 | Lock resolves **4.18.1** |
| csv-parse (override) | ^7.0.3 | 7.0.3 | [✅] | 2026-09-29 | Clears Dependabot **#250** / CVE-2026-85063 (Artillery still declares ^4.x) |
| css-what (override) | ^8.1.0 | 8.1.0 | [✅] | 2026-12-11 | Lock **8.1.0**. Clears Dependabot **#365** / GHSA-4x64-245j-54h4. Cheerio still declares **^6.1.0** |
| joi (override) | ^17.13.9 | 18.3.2 | [⚠️] | 2026-11-14 | Lock **17.13.9**; stay on **17.x** (**18.3.2** available) |
| brace-expansion (override) | ^5.1.2 | 5.1.6 | [✅] | 2026-12-06 | Lock **5.1.6** |
| socket.io-parser (override) | ^4.2.8 | 4.2.8 | [✅] | 2026-12-23 | Artillery transitive; lock **4.2.8** |
| fast-xml-parser (override) | ^5.12.1 | 5.12.1 | [✅] | 2026-11-14 | DoS hardening; Dependabot **#336** already on this floor |
| js-yaml (override) | ^5.6.1 | 5.6.1 | [✅] | 2026-12-23 | Lock **5.6.1**. Artillery load scripts use `artillery/compat-register.mjs` for the upstream ESM and API differences |
| nanoid (override) | ^3.3.20 | 6.0.2 | [✅] | 2026-11-14 | Lock **3.3.20**; stay on **3.x** |
| postcss (override) | ^8.5.34 | 8.5.35 | [✅] | 2026-12-06 | Floor current; lock may omit unused copies |
| uuid (override) | ^14.0.3 | 14.0.3 | [✅] | 2026-12-06 | Lock **14.0.3** |
| form-data (override) | ^4.0.6 | 4.0.7 | [✅] | 2026-07-19 | Dependabot #176; lock **4.0.7** |
| minimatch (override) | ^11.0.31 | 11.0.31 | [✅] | 2026-12-30 | Lock **11.0.31**. Clears Dependabot **#377** / GHSA-p9q2-3w37-w9wr |
| parse5 (override) | ^8.1.1 | 8.1.1 | [✅] | 2026-12-23 | Fixes GHSA-wp8c-jm64-5g84. Cheerio **1.2.0** declares **^7.3.0**, but its API works on **8.x** (checked with a Cheerio smoke test and the Artillery smoke run) |
| cross-spawn | 7.1.2 | 8.0.0 | [✅] | 2026-12-06 | Lock **7.1.2** after Dependabot **#340**; stay on **7.x** |
| ws (override) | ^7.5.16 | 7.5.16 | [✅] | 2026-12-30 | Artillery transitive lock **7.5.16** (Artillery requires **^7.5.13**); GHSA-25qv-j4h4-x525. engine.io-client stays on **8.23.4** |
| engine.io-client ws (override) | ^8.23.4 | 8.23.4 | [✅] | 2026-12-23 | Nested override; lock **8.23.4** |
| domutils (override) | ^4.1.2 | 4.1.2 | [✅] | 2026-12-23 | Clears 6 high advisories (GHSA-42h4-gpjh-8xhf and related). Cheerio **1.2.0** selectors fail on it (`adapter.isTag is not a function`), which is safe only while no Artillery scenario uses `selector` captures. See Security Vulnerabilities |
| TypeScript | ^7.1.2 | 7.1.2 | [✅] | 2026-12-18 | Native TS 7 `tsc`; Playwright transpiles tests itself, so only `tsc --noEmit` uses it |
| @types/node | ^26.6.12 | 26.6.12 | [✅] | 2026-12-18 | Current stable |
<!-- prettier-ignore-end -->

### Vibium Project (vibium/package.json)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Vibium | ^26.11.16 | 26.11.16 | [✅] | 2026-12-06 | Lock **26.11.16** |
| Vitest | ^5.1.2 | 5.1.2 | [✅] | 2026-12-18 | Major bump; requires Node 22.12 / 24 / 26+ |
| TypeScript | ^7.1.2 | 7.1.2 | [✅] | 2026-12-18 | Native TS 7 `tsc` for `npm run type-check` |
| @types/node | ^26.6.12 | 26.6.12 | [✅] | 2026-12-18 | Current stable |
| tsx | ^4.23.16 | 4.23.16 | [✅] | 2026-12-18 | Current stable |
| nanoid (override) | ^3.3.20 | 6.0.2 | [✅] | 2026-11-14 | Lock **3.3.20**; stay on **3.x** |
| postcss (override) | ^8.5.34 | 8.5.35 | [✅] | 2026-12-06 | Lock **8.5.35** |
| brace-expansion (override) | ^5.1.2 | 5.1.6 | [✅] | 2026-12-06 | Floor current; lock may omit unused copies |
| ws | 8.23.4 | 8.23.4 | [✅] | 2026-12-23 | Lock **8.23.4** (`npm update`) |
<!-- prettier-ignore-end -->

### Frontend Project (frontend/package.json)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| React | 19.3.1 | 19.3.1 | [✅] | 2026-11-14 | Pinned with Next **16.5.3** |
| Next.js | 16.5.3 | 16.5.3 | [✅] | 2026-12-18 | Current stable |
| @tanstack/react-query | ^5.108.9 | 5.108.9 | [✅] | 2026-12-23 | Current stable |
| eslint-config-next | 16.5.3 | 16.5.3 | [✅] | 2026-12-18 | Matched to Next |
| axios | ^1.23.0 | 1.23.0 | [✅] | 2026-12-23 | Current stable |
| TypeScript (`@typescript/native`) | npm:typescript@^7.1.2 | 7.1.2 | [✅] | 2026-12-18 | Provides `tsc` (TS 7). Next.js documented side-by-side setup |
| TypeScript 6 API (`typescript`) | npm:@typescript/typescript6@^6.0.2 | 6.0.2 | [✅] | 2026-12-18 | Provides `tsc6` and the TS 6 compiler API. `typescript-eslint` / `eslint-config-next` require `typescript <6.1.0`; do not point `typescript` at TS 7 or ESLint fails to load. `next build` type-check and lint both pass |
| Bootstrap | 5.3.9 | 5.3.9 | [✅] | 2026-11-14 | Current stable |
| React Bootstrap | 2.10.10 | 2.10.10 | [✅] | 2025-12-19 | Updated in PR #51 |
| @testing-library/react | 16.3.3 | 16.3.3 | [✅] | 2026-11-14 | Current stable |
| @testing-library/jest-dom | ^8.0.0 | 8.0.0 | [✅] | 2026-12-18 | Major bump; `vitest.setup.ts` imports `@testing-library/jest-dom/vitest` so matcher types reach Vitest's `expect` |
| @testing-library/user-event | ^14.6.15 | 14.6.15 | [✅] | 2026-12-18 | Current stable |
| jsdom | ^31.3.0 | 31.3.0 | [✅] | 2026-12-18 | Major bump; requires `undici` **^8.14.1** |
| ESLint | ^10.17.0 | 10.17.0 | [✅] | 2026-12-18 | Current stable |
| @types/node | ^26.6.12 | 26.6.12 | [✅] | 2026-12-18 | Current stable across Node projects |
| @types/react | ^19.3.4 | 19.3.4 | [✅] | 2026-12-18 | Current stable |
| @types/react-dom | ^19.3.0 | 19.3.0 | [✅] | 2026-11-14 | Current stable |
| Vite | ^8.4.5 | 8.4.5 | [✅] | 2026-12-23 | Current stable |
| @vitejs/plugin-react | ^6.4.0 | 6.4.0 | [✅] | 2026-12-23 | Current stable |
| @vitest/coverage-v8 | ^5.1.2 | 5.1.2 | [✅] | 2026-12-18 | Matched to Vitest |
| @vitest/ui | ^5.1.2 | 5.1.2 | [✅] | 2026-12-18 | Matched to Vitest |
| vitest | ^5.1.2 | 5.1.2 | [✅] | 2026-12-18 | Major bump; 98 tests pass unchanged |
| ajv (override) | >=6.14.0 | 8.20.0 | [✅] | 2026-12-06 | Nested ESLint lock **6.15.0**; stay on patched **6.x** so ESLint 10 can load draft-04 schemas. Latest overall is **8.20.0** |
| undici (override) | ^8.14.1 | 8.14.1 | [✅] | 2026-12-18 | Raised from **^7.30.5** for jsdom **31** (the only consumer) |
| semver (transitive) | 6.3.2 / 7.8.6 | 7.8.6 | [✅] | 2026-12-18 | Lock raised by `npm audit fix` |
| minimatch (override) | ^11.0.31 | 11.0.31 | [✅] | 2026-12-30 | Security override; lock **11.0.31**. Clears GHSA-p9q2-3w37-w9wr |
| brace-expansion (override) | ^5.1.2 | 5.1.6 | [✅] | 2026-12-06 | Lock **5.1.6** |
| @babel/core (override) | ^8.1.9 | 8.1.9 | [✅] | 2026-12-23 | Lock **8.1.9** |
| flatted (override) | >=3.6.1 | 3.6.1 | [✅] | 2026-12-06 | Lock **3.6.1** |
| nanoid (override) | ^3.3.20 | 6.0.2 | [✅] | 2026-11-14 | Lock **3.3.20**; stay on **3.x** |
| postcss (override) | ^8.5.34 | 8.5.35 | [✅] | 2026-12-06 | Lock **8.5.35** |
| sharp (override) | ^0.35.6 | 0.35.6 | [✅] | 2026-12-06 | Lock **0.35.6** |
| cross-spawn | 7.1.2 | 8.0.0 | [✅] | 2026-12-06 | Lock **7.1.2** after Dependabot **#342**; stay on **7.x** |
<!-- prettier-ignore-end -->

---

## 🐍 Python Dependencies

> **💡 Checking Latest Stable Versions**: To verify the latest stable versions for Python dependencies, use:
> - `pip list --outdated` (shows packages with available updates)
> - Check [PyPI](https://pypi.org/) for specific packages
> - Review Dependabot PRs for automated update suggestions
> - The "Latest Stable" column indicates the newest stable version available (may differ from Current Version if updates are available)

### Root (pyproject.toml)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| numpy | 2.5.5 | 2.5.5 | [✅] | 2026-12-06 | Pinned in pyproject.toml |
| structlog | 26.1.0 | 26.1.0 | [✅] | 2026-07-19 | Major bump from 25.x |
| mypy | 2.5.0 | 2.5.0 | [✅] | 2026-12-18 | Current stable |
| pyright | 1.1.414 | 1.1.414 | [✅] | 2026-11-14 | Pinned in pyproject.toml |
<!-- prettier-ignore-end -->

### Backend (backend/requirements.txt)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| FastAPI | >=0.168.4 | 0.168.4 | [✅] | 2026-12-23 | Floor matches current PyPI |
| Uvicorn | >=0.58.0 | 0.58.0 | [✅] | 2026-12-18 | Floor current (`uvicorn[standard]`) |
| Starlette | >=1.11.2 | 1.11.2 | [✅] | 2026-12-23 | Explicit floor; Starlette 1.10+ `TestClient` prefers `httpx2` |
| Pydantic | >=2.14.4 | 2.14.4 | [✅] | 2026-12-06 | Floor current |
| Pydantic Settings | >=2.16.4 | 2.16.4 | [✅] | 2026-12-06 | Floor current |
| aiosqlite | >=0.22.1 | 0.22.1 | [✅] | 2026-02-13 | Floor unchanged |
| httpx2 | >=2.18.1 | 2.18.1 | [✅] | 2026-12-18 | Replaces `httpx` (Starlette 1.10 deprecation warning for `httpx`) |
| pytest | >=9.2.0 | 9.2.0 | [✅] | 2026-11-14 | Floor raised |
| pytest-asyncio | >=1.5.0 | 1.5.0 | [✅] | 2026-11-14 | Floor raised |
| pytest-cov | >=7.1.0 | 7.1.0 | [✅] | 2026-07-19 | Floor raised |
| python-dotenv | >=1.2.4 | 1.2.4 | [✅] | 2026-11-14 | Floor raised (backend) |
| black | >=26.12.0 | 26.12.0 | [✅] | 2026-12-06 | Floor current |
| ruff | >=0.17.8 | 0.17.8 | [✅] | 2026-12-18 | Floor current |
| urllib3 | >=2.8.1 | 2.8.1 | [✅] | 2026-12-18 | Security floor matches current stable |
| Werkzeug | >=3.1.9 | 3.1.9 | [✅] | 2026-11-14 | Security floor matches current stable |
<!-- prettier-ignore-end -->

### Performance Testing (requirements.txt)

<!-- prettier-ignore-start -->
| Dependency | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Locust | 2.48.0 | 2.48.0 | [✅] | 2026-12-06 | `requests` aligned; CI env-be.yml |
| Requests | 2.34.2 | 2.34.2 | [✅] | 2026-12-06 | Compatible with Locust 2.48.0 |
| python-dotenv | ==1.2.4 | 1.2.4 | [✅] | 2026-11-14 | Pinned in root `requirements.txt` |
| matplotlib | 3.11.2 | 3.11.2 | [✅] | 2026-11-14 | Pinned |
| pandas | 3.1.2 | 3.1.2 | [✅] | 2026-12-06 | Pinned |
| urllib3 | >=2.8.1 | 2.8.1 | [✅] | 2026-12-18 | Security floor matches current stable |
<!-- prettier-ignore-end -->

---

## 🐳 Docker/CI/CD Versions

### Test Image (`Dockerfile`)

<!-- prettier-ignore-start -->
| Component | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Node.js | 26 (NodeSource) | 26 LTS | [✅] | 2026-12-18 | `setup_26.x` in runtime stage and Allure CLI install scripts |
| npm (global) | latest | latest | [✅] | 2026-12-18 | `npm@latest` (Node 26 satisfies npm 12+) |
| Runtime base | eclipse-temurin:25-jdk | 25 JDK | [✅] | 2026-12-18 | Multi-stage; build uses `maven:3.10.3-eclipse-temurin-25`. JDK (not JRE) because `./mvnw test` recompiles in the container |
<!-- prettier-ignore-end -->

### CI Runtimes and GitHub Actions

<!-- prettier-ignore-start -->
| Component | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| Java (setup-java) | 25 | 25 (LTS) | [✅] | 2026-12-18 | `ci.yml`, `env-fe.yml`, `env-be.yml`, `env-fs.yml`, `verify-formatting.yml` |
| Node.js (setup-node) | 26 | 26 (LTS) | [✅] | 2026-12-18 | `ci.yml`, `env-fe.yml`, `env-fs.yml` |
| Python (setup-python) | 3.14 | 3.14 | [✅] | 2026-12-18 | `env-be.yml`, `env-fe.yml`, `env-fs.yml`, `dependency-submission.yml` |
| actions/checkout | v7 | v7 | [✅] | 2026-12-18 | All workflows |
| actions/setup-java | v6 | v6 | [✅] | 2026-12-18 | |
| actions/cache | v6 | v6 | [✅] | 2026-12-18 | Maven repository cache: `actions/cache/save` in Build & Compile (`ci.yml`), `actions/cache/restore` everywhere else (`ci.yml`, `env-fe.yml`, `env-be.yml`, `verify-formatting.yml`, `codeql-analysis.yml`); Maven Wrapper cache |
| actions/setup-node | v7 | v7 | [✅] | 2026-12-18 | |
| actions/setup-python | v7 | v7 | [✅] | 2026-12-18 | |
| actions/upload-artifact | v7 | v7 | [✅] | 2026-12-18 | |
| actions/download-artifact | v8 | v8 | [✅] | 2026-12-18 | |
| actions/github-script | v9 | v9 | [✅] | 2026-12-18 | `version-monitoring.yml` |
<!-- prettier-ignore-end -->

### Selenium Grid (GitHub Actions Workflow)

<!-- prettier-ignore-start -->
| Component | Current Version | Latest Stable | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- | -- |
| selenium/hub | 4.55.0 | 4.55.0 | [✅] | 2026-12-18 | Pinned in compose + CI (`env-fe.yml`); Docker Hub latest **4.55.0** |
| selenium/node-chrome | 4.55.0 | 4.55.0 | [✅] | 2026-12-18 | Keep aligned with hub / `pom.xml` |
| selenium/node-firefox | 4.55.0 | 4.55.0 | [✅] | 2026-12-18 | Local compose.prod + CI |
| selenium/node-edge | 4.55.0 | 4.55.0 | [✅] | 2026-12-18 | amd64 only; local ARM runs it under emulation (`platform: linux/amd64`) |
<!-- prettier-ignore-end -->

**Note**: All Selenium Grid versions are managed via `selenium_version` in `.github/workflows/env-fe.yml` (default: `4.55.0`) and matching tags in `docker-compose*.yml`. Official **`selenium/*`** images are multi-arch (**amd64/arm64**) for hub/chrome/firefox — do not use unmaintained **`seleniarm/*:latest`**.

### Selenium Grid Ports (GitHub Actions Workflow)

<!-- prettier-ignore-start -->
| Port | Current Value | Status | Last Updated | Notes |
| -- | -- | -- | -- | -- |
| Hub Port | 4444 | [✅] | 2025-12-20 | Centralized via `se_hub_port` input |
| Event Bus Publish | 4442 | [✅] | 2025-12-20 | Centralized via `se_pub_port` input |
| Event Bus Subscribe | 4443 | [✅] | 2025-12-20 | Centralized via `se_sub_port` input |
<!-- prettier-ignore-end -->

**Note**: All Selenium Grid ports are now managed via input variables in `.github/workflows/env-fe.yml`

---

## 🔒 Security Vulnerabilities

### Current Status (as of 2026-12-30)

Vulnerability counts change as Dependabot rescans and PRs are merged. Check the live dashboard for current numbers.

**Dependabot Alerts**: https://github.com/CScharer/full-stack-qa/security/dependabot

After the **2026-12-30** Playwright override bumps, `npm audit` reports **0** vulnerabilities in Cypress, Vibium, Playwright, and the frontend.

- **Fixed**: Playwright `ws` **7.5.15 → 7.5.16** (Dependabot **#381** / GHSA-25qv-j4h4-x525) and `minimatch` **11.0.22 → 11.0.31** (Dependabot **#377** / GHSA-p9q2-3w37-w9wr). Cypress already locked `ws` **7.5.16**; frontend already locked `minimatch` **11.0.31**.
- **Fixed**: `parse5` (GHSA-wp8c-jm64-5g84) via the Playwright `parse5` **^8.1.1** override.
- **Fixed with a trade-off**: the 6 high `domutils` **3.2.2** advisories (GHSA-42h4-gpjh-8xhf and five related DoS advisories, all `<=4.0.2`; no 3.x fix exists) come through Artillery **2.0.34** → `cheerio` **1.2.0** (both latest). The Playwright `domutils` **^4.1.2** override clears them, but cheerio-select **2.1.0** (latest) is written for the `domutils` 3 API, so every Cheerio selector fails (`adapter.isTag is not a function`).
- **Why that is safe here**: Artillery uses Cheerio only for `capture`/`match` with a `selector` and for `artillery ping --cheerio`. None of our scenarios or processors use either; our processors drive Playwright directly. `homepage-quick-test.yml` (20/20 page loads) and `applications-flow.yml` (shortened to 10 seconds, 20/20 virtual users) pass with the override. **Do not add `selector` captures** while it is in place.
- **Next step**: remove the override when Cheerio or cheerio-select supports `domutils` 4.

The **2026-12-18** latest-everything refresh moved to Java **25**, Node **26**, Python **3.14**, Maven **3.10.3**, Selenium/Grid **4.55.0**, Hibernate **7.4.18**, Cucumber **8.1.0**, REST Assured **7.0.1**, Allure Java **3.2.0**, Allure3 CLI **3.34.1**, Cypress **16.6.0**, Vitest **5.1.2**, jsdom **31.3.0**, `undici` **^8.14.1**, TypeScript **7.1.2**, and `ws` **7.5.15** / **8.23.3**. Surefire **3.7.0** followed the same day, so no version holds remain beyond the parent-bound overrides.

Before that, after the **2026-12-11** Playwright **1.66.0** bump and Dependabot **#365** `css-what` override, following the **2026-12-06** Batch 1–5 refresh: Selenium/Grid **4.54.0**, Selenide **7.19.3**, Jackson **3.3.0** / 2.x **2.23.0**, Netty **4.2.21**, Guava **33.8.0-jre**, OpenTelemetry **1.68.0**, Next/React **16.5.0 / 19.3.1**, Vite **8.4.1**, Vibium **26.11.16**, Playwright **1.66.0**, Cypress **15.21.2**, Locust **2.48.0**, FastAPI floor **>=0.165.2**, numpy **2.5.5**, pandas **3.1.2**, Allure3 CLI **3.33.0**, Allure2 CLI **2.46.2**, plus npm overrides (`minimatch` **^11.0.10**, Cypress `cross-spawn` **^7.1.2**, `ws` **^7.5.14** / engine.io-client **^8.23.1**, `undici` **^7.30.5**, `qs` **6.17.1**, `joi` **^17.13.9**, `js-yaml` **^5.5.1**, brace-expansion **^5.1.2**, postcss **^8.5.34**, sharp **^0.35.6**, Playwright `css-what` **^8.1.0**). Deferred majors unchanged (TS 7, Vitest 5, Cypress 16, Hibernate 7, undici 8, npm 11 on Node 20). Allure2 Java libraries stay **2.35.6**.

Earlier fixes still relevant: HttpCore 5 **5.4.3** (#241), `nanoid` (#238), brace-expansion/postcss/sharp/js-yaml (#208–#224), Hibernate 6.6 (#93), Next security line (#210–#221), Jackson 3 (#78), Vite (#80–#84), minimatch #35–#37, qs #13, lodash / socket.io-parser overrides, black #40.

### Update Strategy

1. **Immediate**: Review and apply Critical security patches
2. **High Priority**: Review and apply High severity patches
3. **Medium Priority**: Review Moderate vulnerabilities (may be acceptable)
4. **Low Priority**: Review Low vulnerabilities (likely acceptable)

**Note**: Many vulnerabilities may be resolved by applying pending dependency updates listed above.

### Fixing Transitive Dependency Vulnerabilities (npm)

When a vulnerability exists in a transitive dependency (not directly in your `package.json`), use npm's `overrides` feature to force a patched version:

**Example 1**: Fixing `qs` vulnerability in Cypress (Dependabot Alert #1 / #13)
```json
{
  "devDependencies": {
    "qs": "^6.15.0"
  },
  "overrides": {
    "qs": "^6.15.0"
  }
}
```

**Example 2**: Fixing `lodash` in Playwright and Cypress (transitive from Artillery / Cypress)
```json
{
  "overrides": {
    "lodash": "^4.17.24"
  }
}
```
Use **^4.17.24** (or higher patched 4.x): **4.17.23** was still flagged; lockfiles resolve to **4.18.1** as of 2026-04-04.

**Example 3**: Fixing `brace-expansion` (eslint / minimatch) and `socket.io-parser` (Artillery)
```json
{
  "overrides": {
    "brace-expansion": "^5.0.12",
    "socket.io-parser": "^4.2.6"
  }
}
```
Apply `brace-expansion` in **frontend** and **playwright**; add `socket.io-parser` in **playwright** only (where Artillery pulls it). Regenerate lockfiles with `npm install` or `npm install --package-lock-only`, then confirm `npm audit` is clean.

**Example 4**: Fixing `undici` (jsdom / Vitest) and `csv-parse` (Artillery)
```json
{
  "overrides": {
    "undici": "^7.30.1",
    "csv-parse": "^7.0.3"
  }
}
```
Use **`undici` ^7.x only** for jsdom 29 (`>=7.29.1` without an upper bound can resolve **undici 8**, which breaks jsdom). Add `undici` in **frontend**; add `csv-parse` in **playwright** only. Keep Playwright `js-yaml` at **^5.4.1** (Dependabot **#266** / GHSA-r3ph-w7gj-g6xm). Artillery’s default ESM import of `js-yaml` is an upstream issue on both 5.2.x and 5.4.x.

The `overrides` section forces all instances of the package (including transitive dependencies) to use the patched version. After adding the override:
1. Run `npm install` to update `package-lock.json`
2. Verify with `npm audit` - should show 0 vulnerabilities for that package
3. Verify with `npm list <package-name>` - should show patched version throughout dependency tree

**Reference**: See Update History section for resolved vulnerabilities.

---

## 📋 Update History

Entries are newest-first.

### 2026-12-30 (Playwright ws and minimatch)
- **Playwright `ws` ^7.5.15 → ^7.5.16** (lock **7.5.16**). Clears Dependabot **#381** / GHSA-25qv-j4h4-x525. Artillery still requires **7.x**; `engine.io-client` stays on **8.23.4**. Cypress already had **7.5.16** from **#361**.
- **Playwright `minimatch` ^11.0.22 → ^11.0.31** (lock **11.0.31**). Clears Dependabot **#377** / GHSA-p9q2-3w37-w9wr. Matches the frontend override already on **^11.0.31**.
- **Docs**: living tables in VERSION_TRACKING, VERSION_MONITORING, and SECURITY now record Cypress `ws` **7.5.16** and frontend `minimatch` **11.0.31** as well.

### 2026-12-23 (domutils override and PMD cleanup)
- **Playwright `domutils` ^4.1.2 override**: `npm audit` in `playwright/` goes from 6 high to **0**. Cheerio selectors fail on `domutils` 4, which our Artillery scenarios never use; see Security Vulnerabilities.
- **PMD 86 → 0 violations**:
  - `pmd-ruleset.xml` re-adds `AssignmentInOperand` with `allowIncrementDecrement` (plus quickstart's `allowWhile`). The 73 hits were `tab++` / `tab--` passed as the indentation level in the `VivitDataTests` and `Payment` HTML report builders.
  - Code fixes: `///` comments that PMD 7 read as dangling Markdown Javadoc, a duplicate Javadoc in `JavaHelpers`, discarded `toString()` calls in `ISelenium` and `Convert`, an `if` returning a boolean in `AdvancedFeaturesTests`, extra parentheses in `Constants`, and empty `catch` blocks now named `ignored`.
- **Checkstyle 6 → 0 warnings**: `REGISTRY` / `TABLE_CONVERTER` constant names in `Convert` and `ConvertTests`, and shorter declaration-to-use distances in `NegativeTests` and `XML`.

### 2026-12-23 (Cypress 16.7.0 and registry re-check)
- **Cypress 16.6.0 → 16.7.0** (`cypress/package.json` `^16.7.0`, lock **16.7.0**).
- **Registry re-check** of every Maven, npm, Python, Docker, and GitHub Actions pin. Runtimes, Actions majors, Selenium/Grid **4.55.0**, Maven **3.10.3**, and the Allure CLIs were already current.
- **Patch/minor updates applied**:
  - Maven: Selenide **7.19.4**, `allure-maven` **3.2.1**, H2 **2.6.260** (now tracked).
  - Frontend: axios **1.23.0**, `@tanstack/react-query` **5.108.9**, Vite **8.4.5**, `@vitejs/plugin-react` **6.4.0**, overrides `@babel/core` **^8.1.9** and `minimatch` **^11.0.22**.
  - Cypress: `qs` override **6.17.2**.
  - Playwright: overrides `js-yaml` **^5.6.1**, `minimatch` **^11.0.22**, `socket.io-parser` **^4.2.8**, engine.io-client `ws` **^8.23.4**.
  - Vibium: `ws` lock **8.23.4**.
  - Python: FastAPI floor **>=0.168.4**, Starlette floor **>=1.11.2**.
- **New Playwright advisories** (published after 2026-12-18): `parse5` fixed with a **^8.1.1** override. The 6 `domutils` advisories (Artillery → `cheerio`) have no compatible fix and remain; see Security Vulnerabilities.
- **Doc fixes**: lockfile versions that had moved since 2026-12-18 (`brace-expansion` **5.1.6**, `postcss` **8.5.35**, `form-data` **4.0.7**); split the Playwright Artillery / lodash rows; Selenium alignment note now **4.55.0**.
- **Verification**:
  - Docker (Selenium Grid **4.55.0**): Smoke suite and CI suite (11 tests) pass.
  - Native, against the local app and the Docker Grid: Cypress **16.7.0** 10/10, Playwright 19/19, Robot 5/5, Artillery smoke 0 failed virtual users, frontend Vitest 98/98, backend pytest 61/61. `cypress`, `vibium`, and `frontend` audits report 0.
  - `scripts/tests/run-all-tests-docker.sh`: all 5 suites pass (Smoke 13/13 with Secret Manager, Grid 11/11, Cypress 10/10, Playwright 19/19, Robot 5/5) in 49 seconds with a filled Maven cache (about 2.5 minutes on the first run), down from about 7 minutes.
- **`run-all-tests-docker.sh` fixes**:
  - Its Cypress, Playwright, and Robot steps never ran: the image entrypoint is `./mvnw test`, so `bash -c ...` ran as a Maven phase. Robot now passes Maven arguments; Cypress and Playwright run on the host, because the frontend calls the backend at `localhost:8003` from the browser and the Cypress DB helper reads the host database. The UI suites are skipped when the app is not running.
  - Smoke, Grid, and Robot run in parallel containers while Cypress and then Playwright run on the host; `PARALLEL=false` runs them one at a time. Per-suite logs go to `target/run-all-tests/`.
  - `docker-compose.yml` `tests` service: `init: true` (`xvfb-run` hung as PID 1); a `maven-cache` volume for `~/.m2` with Maven file locks for parallel containers; the image's Linux `node_modules` under the `cypress/` and `playwright/` mounts; `GOOGLE_APPLICATION_CREDENTIALS` now points at the mounted `application_default_credentials.json` (it named a missing `service-account-key.json`, so Secret Manager tests skipped).
  - `Dockerfile`: copies `lib/`, `helpers/`, and `tsconfig.base.json`, installs the Cypress binary (npm 12 skips the postinstall), and keeps the Cypress and Playwright caches readable by `appuser`. `.dockerignore` now excludes nested `screenshots/` and `videos/`, which had invalidated the Cypress layer after failed runs.

### 2026-12-18 (Surefire 3.7.0 and re-enabled suites)
- **Maven Surefire 3.5.6 → 3.7.0**:
  - Removed the `surefire-testng` and `surefire-junit-platform` provider dependencies. Surefire now runs everything through the JUnit Platform and adds `testng-engine` **1.1.0** automatically.
  - Replaced the 9 `src/test/resources/testng-*-suite.xml` files with `@Suite` classes in `com.cjs.qa.suites`. `scripts/ci/run-maven-tests.sh` runs `-Dtest=<Name>Suite`; `env-fe.yml` passes suite names. The API suite XML listed four classes that don't exist; `ApiSuite` now selects the `com.cjs.qa.junit.tests.api` package.
  - Added `junit-platform-suite` **6.1.3**. Removed `allure-testng`: with `allure-jupiter` also active, each TestNG test produced 4 Allure results.
  - Registered `GlobalRetryListener` in `META-INF/services/org.testng.ITestNGListener`.
  - Surefire `<parallel>` **methods → classes**. Most TestNG classes keep their WebDriver in an instance field, so parallel methods quit each other's browsers.
- **Re-enabled tests** (commented out in January as "Windows-specific", which none are): `SmokeTests`, `SecretManagerSmokeTest`, `PageObjectGeneratorBrowserTest`, `SimpleGridTest`, `EnhancedGridTests`, `HomePageTests`, `DataDrivenTests`, `NegativeTests`. `EnhancedGridTests` reads `-Dbrowser`; `SecretManagerSmokeTest` reports a skip instead of a pass without credentials.
- **Docker scripts**: `run-smoke-tests.sh` and `run-all-tests-docker.sh` passed `-DsuiteXmlFile`, which `pom.xml` never read, so they ran the whole test tree. They now pass `-Dtest=SmokeSuite` / `CiSuite`. `run-api-tests.sh` had the same problem; it now runs `ApiSuite` plus `APITests.robot`, without Grid or Docker, and installs Robot Framework through `install-robot-framework.sh` when it is missing. That installer now writes `$GITHUB_ENV` only in GitHub Actions, so it also works locally.
- **Verification** (JDK 25, Grid 4.55): Smoke 13, CI 11, Grid 11, Extended 50, Mobile 20, Mobile Browser 8, Responsive 12, Selenide 2, all passing, each running only its own classes.

### 2026-12-18 (TypeScript 7 and remaining patches)
- **TypeScript 7.1.2**:
  - Cypress, Playwright, and Vibium use `typescript` **^7.1.2** directly (`tsc --noEmit` clean).
  - The frontend uses the Next.js side-by-side setup: `@typescript/native` = `npm:typescript@^7.1.2` provides `tsc`, and `typescript` = `npm:@typescript/typescript6@^6.0.2` provides the TS 6 API that `typescript-eslint` needs (`tsc6`).
  - ESLint (same 47 pre-existing problems), `next build` type-check, and Vitest 98/98 all pass.
- **npm**:
  - `ws` override **^7.5.14 → ^7.5.15** (Cypress, Playwright).
  - Playwright engine.io-client `ws` **^8.23.1 → ^8.23.3**.
  - `npm update` refreshed transitive packages within their declared ranges in all four projects; `npm audit` reports 0.
- **Maven**: UCanAccess **5.3.0 → 5.4.0**.
- **Not changed**:
  - Surefire **3.6+**: it rejects `suiteXmlFiles`.
  - netty-tcnative **2.0.87**: managed by the Netty BOM.
  - Override majors: `joi` 18, `nanoid` 6, `cross-spawn` 8, and `ws` 8 are outside what Artillery, Cypress, PostCSS, and ESLint declare.
- **Verification**: Cypress 10/10, Playwright 30 passed, Vibium 6/6, Artillery smoke 0 failures, and frontend lint/build/tests pass.

### 2026-12-18 (latest-everything refresh)
- **Runtimes**:
  - Java **21 → 25**: `pom.xml` `java.version`, all workflows, and Docker `maven:3.10.3-eclipse-temurin-25` / `eclipse-temurin:25-jre`.
  - Maven wrapper **3.9.16 → 3.10.3**.
  - Node **20 → 26 LTS**: workflows, Dockerfile, and the Allure CLI install scripts. Dockerfile npm is now `npm@latest`.
  - Python **3.11 / 3.13 → 3.14** in workflows.
- **GitHub Actions**:
  - `checkout` v7, `setup-java` v6, `setup-node` v7, `setup-python` v7.
  - `upload-artifact` v7, `download-artifact` v8, `github-script` v9.
- **Maven majors**:
  - Hibernate **7.4.18.Final** with `jakarta.persistence-api` **3.2.0**.
  - Cucumber **8.1.0**.
  - REST Assured **7.0.1**: `json-path` renamed to `json-path-gpath`.
  - Allure Java **3.2.0**: `allure-junit5` renamed to `allure-jupiter`, and `AllureHelper` now uses `Allure.attachment` / `AttachmentOptions`.
  - `allure-maven` **3.2.0** with `allure-commandline.version` **2.46.2**.
  - Checkstyle **14.5.0**, Spotless **3.12.0**, Appium **11.1.0**.
  - HtmlUnit **5.10.0** / `htmlunit3-driver` **4.55.0**.
  - POI **6.0.1**, DBUnit **3.5.4**, saucerest **3.2.0**.
  - UCanAccess **5.3.0**, now under `io.github.spannm`.
- **Maven patch/minor**:
  - Selenium **4.55.0** (Grid images match).
  - Netty **4.2.22**, OpenTelemetry **1.69.1**, Jackson **3.3.1** / **2.23.1**, Logback **1.6.10**.
  - HttpClient5 **5.7** / HttpCore5 **5.5.1**, Secret Manager **2.106.0**.
  - Gatling **3.17.0** / plugin **4.23.0**: simulations now use `slos(...)` instead of the deprecated `assertions(...)`.
  - scala-maven-plugin **4.10.2**, exec-maven-plugin **3.8.0**.
  - Rhino **1.9.3**, Jackcess **5.0.4**, joda-time **2.15.2**, org.json **20261213**, plexus-utils **4.3.0**, sqlite-jdbc **3.55.0.0**.
- **npm**:
  - Cypress **16.6.0**: migrated `Cypress.env()` to `Cypress.expose()` and replaced `cy.exec()` with a `queryJobSearchSites` task.
  - Vitest **5.1.2** (frontend + vibium).
  - jest-dom **8.0.0**: setup imports `@testing-library/jest-dom/vitest`.
  - jsdom **31.3.0** with `undici` **^8.14.1**.
  - Next / `eslint-config-next` **16.5.3**, Playwright **1.66.1**, ESLint **10.17.0**, Vite **8.4.4**, `@types/node` **26.6.12**, tsx **4.23.16**.
  - `engines.node` raised to match Cypress 16 / Artillery / Vitest 5.
- **Python**:
  - FastAPI **>=0.168.3**, uvicorn **>=0.58.0**, starlette **>=1.10.0**.
  - `httpx` replaced by `httpx2` **>=2.18.1**.
  - ruff **>=0.17.8**, urllib3 **>=2.8.1**, mypy **2.5.0**.
- **Allure3 CLI**: **3.33.0 → 3.34.1**, now pinned in `config/environments.json`.
- **Held**:
  - TypeScript **7**: blocked by the `eslint-config-next` peer range.
  - Surefire **3.6+**: the `surefire-testng` provider was removed.
  - Override majors for `joi`, `nanoid`, `cross-spawn`, and `ws`.
- **Verification**: Ran the TestNG suites, Cypress, Playwright, Vibium, Vitest, backend pytest, Locust, Robot, Gatling, and Artillery locally on JDK 25 against Grid 4.55. All passed.

### 2026-12-11 (Dependabot #365 css-what)
- **npm (playwright)**: Added `css-what` override **`^8.1.0`** (lock **8.1.0**) for GHSA-4x64-245j-54h4 / CVE-2026-141401. Artillery → Cheerio still declares `css-what` **^6.1.0**; the override forces the patched **8.1.0** release. Also clears the related `css-what` stack-overflow advisories GHSA-2xp8-p559-r942 and GHSA-9j36-46c5-8qff.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README refreshed for the `css-what` override.

### 2026-12-11 (Playwright 1.66.0)
- **npm (playwright)**: `@playwright/test` **^1.65.2 → ^1.66.0** (lock **1.66.0**). Artillery still vendors `@playwright/test` **1.62.1**.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README / playwright README refreshed for Playwright **1.66.0**.

### 2026-12-06 (Batch 5 Allure CLI refresh)
- **Allure CLI**: Allure3 CLI **3.0.0 → 3.33.0** (configured default); Allure2 CLI **2.36.0 → 2.46.2** so `allure.reportVersion` can switch to **2**. Allure2 Java libraries stay **2.35.6**. Pins live in `config/environments.json` and `src/test/resources/config/environments.json`; install-script defaults follow those pins.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / ALLURE_REPORTING refreshed for the new CLI pins.

### 2026-12-06 (Batch 4 Python pins and floors)
- **Python**: numpy **2.5.4 → 2.5.5**; pandas **3.1.1 → 3.1.2**; Locust **2.47.0 → 2.48.0** (`requirements.txt` and `env-be.yml`); FastAPI **>=0.162.7 → >=0.165.2**; uvicorn **>=0.54.0 → >=0.55.0**; pydantic **>=2.14.3 → >=2.14.4**; pydantic-settings **>=2.16.3 → >=2.16.4**; httpx **>=0.28.1 → >=0.29.0**; black **>=26.10.1 → >=26.12.0**; ruff **>=0.17.5 → >=0.17.6**. `requests==2.34.2` stays aligned with Locust **2.48.0**.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README refreshed for the new current pins.

### 2026-12-06 (Batch 3 npm override floors)
- **npm overrides**: brace-expansion **^5.0.13 → ^5.1.2** (Playwright/frontend lock **5.1.2**; Cypress/Vibium may omit unused copies); postcss **^8.5.33 → ^8.5.34** (Vibium/frontend lock **8.5.34**); Playwright js-yaml **^5.5.0 → ^5.5.1** (lock **5.5.1**); uuid **^14.0.0 → ^14.0.3** (Playwright lock **14.0.3**); frontend undici **^7.30.2 → ^7.30.5**; `@babel/core` **^8.0.1 → ^8.1.5**; flatted **>=3.4.2 → >=3.6.1**; sharp **^0.35.5 → ^0.35.6**. ESLint stays on nested `ajv` **6.15.0**.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README refreshed for the new current pins.

### 2026-12-06 (Batch 2 Node toolchain refresh)
- **npm**: `@types/node` **26.6.6 → 26.6.11** in cypress/playwright/vibium/frontend; Vibium **26.8.21 → 26.11.16**; Next / `eslint-config-next` **16.4.6 → 16.5.0**; axios **1.21.1 → 1.22.0**; Vite **8.3.8 → 8.4.1**; ESLint **10.15.0 → 10.16.0**; `@tanstack/react-query` **5.107.1 → 5.108.6**; `@testing-library/user-event` **14.6.10 → 14.6.14**; `@types/react` **19.3.0 → 19.3.3**; `@vitejs/plugin-react` **6.3.0 → 6.3.1**. Nested frontend override keeps ESLint on patched `ajv` **^6.14.0** so ESLint 10 can load `json-schema-draft-04.json`.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README refreshed for the new current pins.

### 2026-12-06 (Batch 1 Maven / Grid refresh)
- **Maven**: Selenium **4.52.0 → 4.54.0**, `htmlunit3-driver` **4.54.0**, Selenide **7.19.3**, Gatling **3.16.1**, gatling-maven-plugin **4.22.4**, WebDriverManager **6.4.1**, Logback **1.6.8**, Netty **4.2.21.Final**, MSSQL JDBC **13.6.3.jre11**, PostgreSQL JDBC **42.7.15**, HttpCore 5 **5.5**, Secret Manager **2.102.0 → 2.103.0**, org.json **20260814**, Mockito **5.25.0**. Secret Manager **2.104.0** is published on Central, but required transitives are missing there, so Batch 1 stops at **2.103.0**.
- **CI/Docker**: `env-fe.yml` + `docker-compose*.yml` Grid images **4.54.0**.
- **Maven wrapper**: **3.9.11 → 3.9.16**. Stay on the **3.9.x** line.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / Grid guides refreshed for the new current pins.

### 2026-12-06 (version-doc sync after Dependabot merges)
- **Docs only**: Synced living version tables to the repo after Dependabot merges that did not refresh docs: **#335** `org.json` **20260719**, **#336** `fast-xml-parser`, **#339** vibium `ws` **8.23.1**, **#340 / #342** `cross-spawn` **7.1.2**, **#341** playwright `minimatch` **11.0.10**. Also recorded TestNG resolved **7.12.0** (docs had **7.11.0**) and vibium `brace-expansion` override **^5.0.13**.
- **Latest Stable** columns refreshed from Maven Central / npm / PyPI / Docker Hub so `[⚠️]` marks anything behind, including Maven wrapper **3.9.11** vs **3.10.2** and Allure3 CLI **3.0.0** vs **3.33.0**.
- **Living pins**: README TestNG **7.12.0** / REST Assured **6.3.0** / JUnit **6.1.3** / WebDriverManager **6.4.0**; ALLURE_REPORTING Java libraries **2.35.6**.

### 2026-12-06 (Dependabot #350 / #357 / #359 / #360 and `ws` GHSA-37g9-w4hg-h9qr)
- **npm (cypress)**: Added `cross-spawn` override **`^7.1.2`** (lock **7.1.2**) for GHSA-ghv9-86vm-4v8m / GHSA-m6qr-m48x-3xhh / GHSA-w3gc-668g-rf8f. Clears Dependabot **#350** / **#359** / **#360**. Stay on **7.x** (`cross-spawn` **8.0.0** is a major).
- **npm (frontend)**: Raised `minimatch` override **`^11.0.8` → `^11.0.10`** (lock **11.0.10**) for GHSA-3924-r96c-gp9w / CVE-2026-141514. Clears Dependabot **#357**. Playwright already locked **11.0.10** in #341.
- **npm (cypress + playwright)**: Raised `ws` to patched **7.5.14**; Playwright nested `engine.io-client` override keeps Socket.IO on **8.23.1**. Clears GHSA-37g9-w4hg-h9qr / CVE-2026-140009 (memory-exhaustion DoS). Vibium already locked **8.23.1** in #339. GitHub Dependabot had not opened `ws` alerts yet; `npm audit` reported high.
- **Verify**: cypress / frontend / playwright / vibium `npm audit` clean; Cypress `tsc`; Playwright `test --list`; frontend Vitest + `next build`.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README refreshed.

### 2026-12-01 (Playwright 1.65.2)
- **npm (playwright)**: `@playwright/test` **^1.65.1 → ^1.65.2** (lock **1.65.2**). Artillery still vendors `@playwright/test` **1.62.1**.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README / playwright README refreshed for Playwright **1.65.2**.

### 2026-11-14 (Surefire pin revert)
- **Maven**: Reverted `maven-surefire-plugin` / `surefire-testng` / `surefire-junit-platform` **3.6.1 → 3.5.6**. Plugin **3.6.1** resolves, but **`surefire-testng:3.6.1` is not on Maven Central** (provider line tops out at **3.5.6**), which broke CodeQL Java Autobuild and Docker image build (`mvn package -DskipTests` still resolves Surefire providers).
- **Docs**: VERSION_TRACKING known-updates + Surefire row refreshed.

### 2026-11-14 (comprehensive stable refresh)
- **Maven**: Selenium **4.49.0 → 4.52.0**, Selenide **7.19.1**, Cucumber **7.34.9**, REST Assured **6.3.0**, Jackson **3.3.0** / 2.x **2.23.0**, Netty **4.2.20.Final**, Guava **33.8.0-jre**, OpenTelemetry **1.68.0**, Hibernate **6.6.59.Final**, JSoup **1.24.1**, Gatling **3.16.0**, Allure2 Java **2.35.6**, HttpClient5/HttpCore5 **5.6.5 / 5.4.4**, Surefire kept at **3.5.6** after 3.6.1 provider gap, Compiler plugin **3.16.0**, Checkstyle **13.11.0**, SpotBugs **4.10.5**, Logback **1.6.6**, plus related patch/minor bumps. Deferred: Hibernate **7**, Cucumber **8**, Checkstyle **14**, Appium **11**, HtmlUnit **5**, POI **6**, Spotless **3**, DBUnit **2.8.0**.
- **CI/Docker**: `env-fe.yml` + `docker-compose*.yml` Grid images **4.52.0**; `env-be.yml` Locust **2.47.0**.
- **npm**: Next/React **16.4.6 / 19.3.1**, Playwright **1.65.1**, Cypress **15.21.2**, Vite **8.3.8**, ESLint **10.15.0**, `@types/node` **26.6.6**; overrides raised (`minimatch`, `undici`, `qs`, `postcss`, `nanoid`, `brace-expansion`, `js-yaml`, `fast-xml-parser`, **`joi` ^17.13.9**). Deferred: TypeScript **7**, Vitest **5**, Cypress **16**, jest-dom **7**, undici **8**.
- **Python**: FastAPI/uvicorn/pydantic/ruff/black floors raised; Locust **2.47.0**, matplotlib **3.11.2**, pandas **3.1.1**, numpy **2.5.4**, mypy **2.4.1**, pyright **1.1.414**.
- **Verify**: `./mvnw -DskipTests compile`; frontend/cypress/vibium `npm audit` clean; playwright `npm audit` clean after `joi` override.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README / SELENIUM_GRID guides refreshed.

### 2026-11-04 (Dependabot #345 / #346 minimatch)
- **npm (frontend + playwright)**: Raised `minimatch` override to **`^11.0.1`** (lock **11.0.4**) for GHSA-g3hv-75wg-m249 / CVE-2026-118764 (globparts amplification DoS; advisory range `< 11.0.1`). Replaced Playwright’s older per-parent pins (**9.0.7** / **5.1.8** / **3.1.4**) with the single floor. Clears Dependabot **#345** / **#346**.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README refreshed.

### 2026-11-04 (Dependabot #315 / #317 / #320 / #328 / #330–#333 / #342 / #343)
- **Maven**: Guava **33.7.1-jre → 33.7.2-jre** (Dependabot **#342**); OpenTelemetry BOM **1.64.0 → 1.67.0** (Dependabot **#343**).
- **npm (frontend)**: Vitest / `@vitest/*` **^4.1.11 → ^4.1.12** (clears **#315** / **#317**); `undici` override **^7.30.0 → ^7.30.1** (clears **#328** / **#330–#333**). Stay on **undici 7.x** (8.x breaks jsdom 29).
- **npm (cypress)**: `qs` override **6.16.0 → 6.16.1** (clears **#320**).
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README refreshed for the pins above.

### 2026-10-14 (Playwright 1.64.1 + Dependabot #291 / #300)
- **npm (playwright)**: `@playwright/test` **^1.63.0 → ^1.64.1** (lock **1.64.1**). Artillery still vendors `@playwright/test` **1.62.1**.
- **npm (playwright)**: transitive `http-cache-semantics` **4.2.0 → 4.3.0** (`got` → `cacheable-request`). Clears Dependabot **#291** / CVE-2026-93748 (advisory range `<= 4.2.0`).
- **npm (frontend)**: transitive `source-map-js` **1.2.1 → 1.2.2** (PostCSS, css-tree, magicast). Clears Dependabot **#300** / CVE-2026-93749 (patched in **1.2.2**).
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README refreshed for Playwright **1.64.1**.

### 2026-09-29 (Dependabot #266 js-yaml)
- **npm (playwright)**: Raised `js-yaml` override **5.2.2 → ^5.4.1** (lock **5.4.2**) to clear Dependabot **#266** / GHSA-r3ph-w7gj-g6xm (`maxTotalMergeKeys` CPU DoS). Prior exact **5.2.2** pin was a mistaken Artillery workaround; Artillery’s `import YAML from 'js-yaml'` fails the same way on 5.2.x and 5.4.x under modern Node ESM.
- **Verify**: `playwright` `npm audit` clean; `npx playwright test --list` OK.

### 2026-09-29 (comprehensive stable refresh)
- **Maven**: Selenium **4.49.0**, Selenide **7.18.2**, WebDriverManager **6.4.0**, JSoup **1.23.2**, Netty **4.2.18.Final**, `htmlunit3-driver` **4.48.0**; Jackson 3/2.x already at **3.2.2** / **2.22.2** in `pom.xml`.
- **CI**: `env-fe.yml` default Grid **4.49.0** (aligned with `pom.xml`).
- **Docker**: Local `docker-compose*.yml` switched from **`seleniarm/*:latest`** to pinned **`selenium/*:4.49.0`** (multi-arch; clears Phase 4 version-validator warnings). See `docs/work/20260406_SELENIUM_DOCKER_IMAGE_TAGS.md`.
- **npm**: Frontend dev toolchain (ESLint **10.11**, `@types/node` **26.6.3**, Vitest **4.1.11**, testing-library patches, sharp **0.35.5**, postcss **8.5.28**); Cypress **15.21.1** + `qs` **6.16.0**; Vibium **26.8.21**; `@types/node` **26.6.3** in playwright/cypress/vibium.
- **Verify**: `./mvnw -DskipTests compile`, frontend **98** Vitest tests + `next build`, cypress `tsc`, vibium `tsc`, frontend/cypress audits clean (playwright: Artillery `js-yaml` pin trade-off).

### 2026-09-29 (Dependabot #250 / #259 / #268–#275)
- **Maven**: Removed unused legacy **`org.seleniumhq.selenium.grid:selenium-grid-hub`** and **`selenium-grid-core`** (**1.0.5**). Clears Dependabot **#259** / **CVE-2026-84939** (FreeMarker path traversal). Grid runtime unchanged (Docker/CI Selenium **4.49.0**; modern `selenium-grid` / `selenium-server` deps retained).
- **npm (frontend)**: Next **16.3.7**, React **19.3.0**, `eslint-config-next` **16.3.7**, axios **^1.20.0**, `@tanstack/react-query` **^5.104.0**, Vite **^8.3.1**; overrides **`undici` ^7.30.0**, **`brace-expansion` ^5.0.12**. Clears Dependabot **#268–#275**. Verified `npm test -- --run` (98 tests) and `next build`.
- **npm (playwright)**: `@playwright/test` **^1.63.0**; overrides **`csv-parse` ^7.0.3**, **`brace-expansion` ^5.0.12**; **`js-yaml` pinned 5.2.2** for Artillery compatibility. Clears Dependabot **#250**. Verified `npm audit` clean and Playwright test listing.
- **Docs**: VERSION_TRACKING / VERSION_MONITORING / SECURITY / README / docs README / SELENIUM_GRID.md updated.

### 2026-08-13 (Dependabot #241 httpcore5)
- **Maven**: Bumped Apache HttpClient 5 **5.6.1 → 5.6.3** and pinned Apache HttpCore 5 (`httpcore5` / `httpcore5-h2`) to **5.4.3** in `dependencyManagement`. Clears Dependabot **#241** / CVE-2026-54399 (HTTP/1 header parsing memory-exhaustion DoS). `httpclient5` 5.6.1 resolved `httpcore5` **5.4**, which is still in the vulnerable range (`< 5.4.3`).
- **Docs**: VERSION_TRACKING / README / SECURITY / VERSION_MONITORING refreshed for the HttpClient 5 / HttpCore 5 pins.

### 2026-08-08 (Dependabot #238 nanoid + doc version sync)
- **npm**: Added `nanoid` override **^3.3.17** (lock **3.3.18**) in frontend, playwright, and vibium to clear GHSA-2v37-7h3g-55p8 / CVE-2026-67213 (infinite loop when custom generator size is 0). Regenerated lockfiles.
- **Docs**: Synced living version docs with repo pins — JSoup **1.23.1**, Allure2 Java **2.35.3**, vibium `postcss` lock **8.5.25**, frontend/playwright/vibium `nanoid` rows, Cypress `uuid`/`yauzl` overrides, and refreshed README / SECURITY / VERSION_MONITORING / ALLURE_REPORTING summaries.

### 2026-07-26 (Dependabot npm security overrides)
- **npm**: Raised overrides — `brace-expansion` **^5.0.5 → ^5.0.8** (frontend + playwright), `postcss` **^8.5.10 → ^8.5.18** (frontend + playwright + vibium; lock **8.5.23** / **8.5.20**), Playwright `js-yaml` **^5.2.1 → ^5.2.2**, frontend `sharp` **^0.35.3** (clears Dependabot #211; Next still declares optional `^0.34.5`). Regenerated lockfiles; `next build` verified with sharp 0.35.3.
- **Docs**: VERSION_TRACKING / README / SECURITY / monitoring refreshed for the pins above.

### 2026-07-19 (deferred major bumps)
- **Maven**: Jackson 2.x **2.21.5 → 2.22.1** (annotations **2.22**); Hibernate **5.6.15.Final → 6.6.54.Final** (`org.hibernate.orm:hibernate-core`, Jakarta Persistence **3.1**, dropped `hibernate-entitymanager`); migrated test JPA bootstrap (`javax.persistence` → `jakarta.persistence`, `persistence.xml` 3.0).
- **npm**: `@types/node` **25.9.5 → 26.1.1** across frontend/cypress/playwright/vibium; Playwright `js-yaml` override **3.15.0 → 5.2.1**; frontend `@babel/core` override **7.29.6 → 8.0.1**. Regenerated lockfiles. Modernized tsconfigs (`moduleResolution: bundler`, removed `baseUrl` / `ignoreDeprecations`). **TypeScript 7 attempted but reverted to 6.0.3** — the native TS 7 package breaks Next 16's built-in type-check step and `eslint-config-next` (typescript-eslint peer `>=4.8.4 <6.1.0`), which hung the CI frontend startup.
- **Python**: `pyproject.toml` mypy **1.20.0 → 2.3.0**, structlog **25.5.0 → 26.1.0**.
- **Docs**: VERSION_TRACKING / README / SECURITY / monitoring / worklog refreshed for the majors above. Hibernate 7.x left for a later pass.

### 2026-07-19 (safe stable bump + mobile tearDown fix)
- **Maven**: Selenium/Selenide **4.49.0 / 7.17.0**; Jackson 3 **3.2.1**; Netty **4.2.16.Final**; Log4j **2.26.1**; Logback **1.5.38**; Cucumber **7.34.4**; REST Assured **6.0.1**; Gatling **3.15.1**; JUnit **6.1.2**; Allure Java **2.35.3**; Checkstyle **13.8.0**; SpotBugs **4.10.3** (+ plugin **4.10.3.0**); OpenTelemetry **1.64.0**; PostgreSQL JDBC **42.7.13**; htmlunit3-driver **4.49.0**; Surefire **3.5.6**; Compiler plugin **3.15.0**; Secret Manager **2.94.0**; Appium **10.1.1**. Hibernate remains **5.6.15.Final**. Jackson 2.x remains **2.21.5** (2.22.1 available).
- **npm**: Next/React **16.2.10 / 19.2.7**; Vite **8.1.5**; Vitest **4.1.10**; axios **1.18.1**; Cypress **15.18.1**; Playwright **1.61.1**; Vibium **26.5.31**; Artillery **2.0.33**; related overrides (`qs`, `fast-xml-parser`).
- **Python**: FastAPI/uvicorn/ruff/black floors raised; Locust **2.45.0**, requests **2.34.2**.
- **CI**: `env-fe.yml` default `selenium_version` **4.49.0**.
- **Tests**: `MobileBrowserTests` uses `ThreadLocal` WebDriver + defensive `quit()` so parallel Surefire methods cannot fail tearDown on a shared/dead Grid session.

- **Follow-up safe bump (same day)**: TypeScript **6.0.3** + `@types/node` **25.9.5** across all Node projects; `@vitejs/plugin-react` **6.0.3**, `jsdom` **29.1.1**, `tsx` **4.23.1**; Jackson 3 **3.2.1**; Surefire **3.5.6**; Compiler plugin **3.15.0**; Secret Manager **2.94.0**; Appium **10.1.1**; Python floors (pydantic/pytest/urllib3/werkzeug); matplotlib **3.11.1**, pandas **3.0.3**; pyproject numpy **2.5.1**, pyright **1.1.411**.


### 2026-07-19 (security / dependency refresh)
- **Maven**: Jackson 3 **3.1.1 → 3.1.4**; Jackson 2.x **2.21.2 → 2.21.5** (+ annotations **2.21**, explicit jackson-databind 2.x); Netty **4.2.12.Final → 4.2.15.Final**; Log4j **2.25.3 → 2.25.4**; Logback **1.5.32 → 1.5.35**; PostgreSQL JDBC **42.7.10 → 42.7.11**. Hibernate remains **5.6.15.Final** (Dependabot #93 pending patched release).
- **npm**: Next **16.2.2 → 16.2.6**; Vite **8.0.5 → 8.0.16**; axios **1.14 → 1.16**; overrides added/raised for **form-data ^4.0.6**, **js-yaml ^3.15.0**, **@babel/core ^7.29.6**, **fast-xml-parser ^5.7.0**, **qs ^6.15.2** (PRs #282–#283).
- **Docker**: Global npm pinned to **npm@11** on Node 20 (do not use `npm@latest` / npm 12+ without Node 22+). Fixes CI image build `EBADENGINE` failure.
- **Docs**: Refreshed VERSION_TRACKING tables, security status, Docker guides, README pins, and related process docs.

### 2026-04-06 (comprehensive stable bump)
- **Scope**: Raised Maven, npm, Python, and CI defaults to current **stable** releases. Skipped Maven Central **pre-releases** (alphas, betas, milestones, RCs). **DBUnit** intentionally left at **2.8.0** (3.x is a breaking migration for existing tests). Carries forward **main** security/doc work: Jackson **3.1.1** (Dependabot #78), Vite **^8.0.5** / lock **8.0.5** (#80, #82, #84), and README `config/` / `xml/` plus `scripts/quality/validate-dependency-versions.sh` references.
- **Maven (`pom.xml`)**: Selenium **4.41.0**, Cucumber **7.34.3**, Netty BOM line **4.2.12.Final**, Jackson **3.1.1** + jackson-core **2.21.2**, Selenide **7.15.1**, Allure Java **2.33.0**, Gatling **3.15.0** + plugin **4.21.5**, Surefire **3.5.5**, Spotless **2.46.1**, PMD plugin **3.28.0**, SpotBugs plugin **4.9.8.3**, JMeter plugin **3.8.0**, Scala plugin **4.9.10**, Mockito **5.23.0**, Appium **10.1.0**, WebDriverManager **6.3.4**, Checkstyle **13.4.0**, Secret Manager **2.88.0**, MSSQL JDBC **13.4.0.jre11**, PostgreSQL JDBC **42.7.10**, SQLite JDBC **3.51.3.0**, htmlunit3-driver **4.41.0**, PDFBox **3.0.7**, Logback **1.5.32**, Allure Maven plugin **2.17.0**, plus additional patch bumps (ByteBuddy, Commons Logging, Joda, Objenesis, Rhino, etc.).
- **npm**: Frontend **Next 16.2.2**, **TypeScript 6.0.2**, **Vitest/Vite toolchain 4.1.2 / 8.0.5**, **jsdom 29**, **ESLint 10.2**, **axios 1.14**, **@tanstack/react-query 5.96.x**; Cypress **15.13.x**; Playwright **1.59.x**; Vibium **26.3.18**; engines **Node >=20**. Regenerated all `package-lock.json` files (`npm install`).
- **Python**: `backend/requirements.txt` floors for **FastAPI 0.135.x**, **uvicorn 0.44+**, **pydantic-settings 2.13+**, **ruff 0.15.9+**; root `requirements.txt` **Locust 2.43.4**, **requests 2.33.1**, **pandas 3.0.2**; `pyproject.toml` **numpy 2.4.4**, **mypy 1.20.0**, **pyright 1.1.408**; `data/core/tests/requirements.txt` pytest floors; `.github/workflows/env-be.yml` pip install aligned with Locust/requests.
- **CI**: `.github/workflows/env-fe.yml` default `selenium_version` **4.41.0** (matches `pom.xml`).
- **Docs**: Root `README.md` badges and dependency table; this file’s tables and review metadata; infrastructure/testing guides that reference the Grid default were updated to **4.41.0** where they document the live default.
- **Verify**: `./mvnw -DskipTests compile` and `frontend` `npm test -- --run` (98 tests) succeeded locally after the bump.

### 2026-04-04
- **Security Fix - npm (Dependabot #75–#78)**: Cleared `npm audit` findings across **frontend**, **cypress**, and **playwright** using `overrides` and updated lockfiles.
  - **brace-expansion** `^5.0.5` → resolved **5.0.5** (GHSA-f886-m6hf-6m8v, moderate) in `frontend/package.json` and `playwright/package.json`.
  - **lodash** `^4.17.24` → resolved **4.18.1** in `cypress/package.json` and `playwright/package.json` (replaces vulnerable **4.17.23** from Cypress and older transitive lines; GHSA-r5fr-rjxr-66jc, GHSA-f23m-r3pf-42rh).
  - **socket.io-parser** `^4.2.6` → resolved **4.2.6** in `playwright/package.json` only (GHSA-677m-j7p3-52f9, high; Artillery transitive).
- **Documentation**: Refreshed Node.js override rows, security section, worked examples, and review dates in this file.

### 2026-03-13
- **Security Fix - black (Python backend)**: Addressed Dependabot #40 (high)
  - `black` 25.12.0 → 26.3.1 in `backend/requirements.txt`
  - Fixes arbitrary cache file writes via unsanitized `--python-cell-magics` filenames
  - Implemented via PR #212 (`chore/update-black-26.3.1`)
- **Node.js Optional Updates → Current Stable**:
  - **Frontend**: `@testing-library/react` 16.3.1 → 16.3.2, `@types/node` 25.3.3 → 25.5.0, `@types/react` 19 → 19.2.14, `@vitejs/plugin-react` 5.1.2 → 6.0.0, `vite` added at 8.0.0, `@vitest/coverage-v8` 4.0.16 → 4.1.0, `@vitest/ui` 4.0.16 → 4.1.0, `eslint` 9.39.2 → 10.0.3, `jsdom` 27.4.0 → 28.1.0, `vitest` 4.0.16 → 4.1.0.
  - **Cypress**: `@types/node` 25.3.3 → 25.5.0.
  - **Playwright**: `@types/node` 25.3.3 → 25.5.0.
  - **Vibium**: `vibium` 0.1.2 → 26.3.11, `@vibium/*` 0.1.2 → 26.3.11, `vitest` 4.0.16 → 4.1.0, `@types/node` 25.3.3 → 25.5.0.
- **Documentation**: Updated Python backend and Node.js sections and review dates in `VERSION_TRACKING.md`

### 2026-02-13
- **Security Fix - Jackson (Maven)**: Addressed Dependabot #26, #27 (high)
  - **Jackson 3**: `jackson.version` 3.0.3 → 3.1.0 in `pom.xml` (tools.jackson.core jackson-core DoS)
  - **Jackson Core 2.x**: Added explicit `com.fasterxml.jackson.core:jackson-core:2.21.1` in `pom.xml` to override vulnerable 2.20.0 from cucumber-reporting (Dependabot #27)
- **Security Fix - minimatch (npm, playwright)**: Addressed Dependabot #35, #36, #37 (high) - ReDoS in matchOne()
  - Added npm `overrides` in `playwright/package.json`: minimatch 9.0.7, 5.1.8 (filelist), 3.1.4 (glob, matcher-collection)
- **Version check – VERSION_TRACKING.md**: Comprehensive review and doc updates
  - **Last Review / Next Review**: Set to 2026-02-13 / 2026-03-01
  - **REST Assured note**: Jackson 3.0.0 → 3.1.0
  - **Cypress**: Added qs ^6.14.2 row (Dependabot #13)
  - **Playwright**: Added fast-xml-parser and minimatch override rows (Dependabot #11, #35–#37)
  - **Frontend**: Next.js 16.1.1 → 16.1.5 (per package.json)
  - **Backend**: Pydantic Settings 2.0.3 → >=2.12.0, aiosqlite 0.21.0 → >=0.22.1, ruff 0.14.9 → >=0.14.10; FastAPI note (>=0.124.4)
  - **Security section**: Stale counts removed; qs example updated to ^6.14.2; reference to recent fixes added
  - **Document Maintenance**: Last Updated 2026-02-13, Next Review 2026-03-01
- **Stable vs. latest**: Added subsection clarifying that all dependencies are on stable builds; some have optional patch/minor updates available. Added "Known available updates" table (Frontend: next 16.1.6, react 19.2.4; Cypress: cypress 15.11.0, qs 6.15.0, @types/node 25.3.3; Playwright: @playwright/test 1.58.2, artillery 2.0.30, @types/node 25.3.3). Updated Node.js tables: "Latest Stable" and status [⚠️] where updates exist; notes indicate updates are optional.
- **Bump all Node.js deps to current stable**: Applied optional updates across frontend, cypress, playwright, vibium. Frontend: next 16.1.5→16.1.6, react/react-dom 19.2.3→19.2.4, @tanstack/react-query 5.90.16→5.90.21, axios 1.13.5→1.13.6, eslint-config-next 16.1.1→16.1.6, @types/node 25→25.3.3. Cypress: cypress 15.8.1→15.11.0, qs 6.14.2→6.15.0, @types/node 25→25.3.3. Playwright: @playwright/test 1.57.0→1.58.2, artillery 2.0.0→2.0.30, @types/node 25→25.3.3. Vibium: @types/node 25→25.3.3. Lockfiles updated; VERSION_TRACKING tables set to [✅] and "Bumped to current stable".
- **Security Fix - ajv (Frontend)**: Addressed 1 moderate (ReDoS in `$data` option, GHSA-2g4f-4pwh-qvx6). Ran `npm audit fix` (ajv 6.12.6→6.14.0 from eslint transitive) and added `overrides: { "ajv": ">=6.14.0" }` in `frontend/package.json` to keep the fix durable. Frontend `npm audit` now reports 0 vulnerabilities.

### 2026-01-25
- **Version Check**: Comprehensive dependency version verification completed
- **Selenium**: Updated from 4.39.0 → 4.40.0 (released 2026-01-18)
  - Updated `pom.xml` selenium.version property
  - Updated `.github/workflows/env-fe.yml` default selenium_version input
  - Aligned client and server versions
  - Status changed from [⚠️] to [✅] - Current stable version
- **All Other Dependencies**: Verified current versions match latest stable releases

### 2026-01-24
- **Maven Compiler Plugin**: 3.13.0 → 3.14.1 (Current stable version)
- **Security Fix - logback-core (Maven)**: Added explicit dependency override for `ch.qos.logback:logback-core` version 1.5.25 to override vulnerable 1.5.20 from Gatling transitive dependency. Vulnerability: ACE vulnerability in configuration file processing (CVE). Fixed in `pom.xml` via PR #190.
- **Security Fix - lodash (npm)**: Added npm `overrides` to force lodash >=4.17.23 in `playwright/package.json` to override vulnerable 4.17.21 from artillery transitive dependency. Vulnerability: Prototype Pollution in `_.unset` and `_.omit` functions (CVE). Fixed via PR #191.

### 2025-12-30
- **Version Verification**: Completed comprehensive dependency verification
- **Cypress**: 15.2.0 → 15.8.1 (current stable)
- **TypeScript**: 5.9 → 5.9.3 (current stable) - All projects
- **React**: 19.2.1 → 19.2.3 (current stable)
- **Next.js**: 16.0.10 → 16.1.1 (current stable)
- **@tanstack/react-query**: 5.90.12 → 5.90.16 (current stable)
- **eslint-config-next**: 16.1.0 → 16.1.1 (current stable)
- **jsdom**: 27.3.0 → 27.4.0 (current stable)
- **Jackson Databind**: 3.0.0 → 3.0.3 (current stable)
- **MSSQL JDBC**: 13.2.0.jre11 → 13.2.1.jre11 (current stable)
- **Maven Compiler Plugin**: 3.13.0 → 3.14.1 (current stable, updated 2026-01-24)
- **Outdated Dependencies Document**: Created `docs/work/20251230_OUTDATED_DEPENDENCIES.md` with 10 outdated dependencies identified
- **Security Fix - qs (npm)**: Fixed Dependabot alert #1 (High severity) by adding `qs@^6.14.1` as direct dependency and using npm `overrides` to force patched version throughout dependency tree. Vulnerability: ArrayLimit bypass in bracket notation allows DoS via memory exhaustion (GHSA-6rw7-vpxm-498p). Fixed in `cypress/package.json`.
- **Dependency Fix - requests (Python)**: Adjusted `requests` from 2.32.5 to 2.32.4 in `requirements.txt` and `.github/workflows/env-be.yml` to resolve dependency conflict with Locust 2.42.6 (requires `requests<2.32.5`). This fixes the dependency submission workflow failure.

### 2025-12-20
- **Selenium Grid**: Centralized version (4.39.0, updated to 4.40.0 on 2026-01-25) and ports via workflow input variables
- **Document Created**: Initial version tracking document

### 2025-12-19
- **REST Assured**: 5.5.6 → 6.0.0 (PR #51)
- **Cypress**: 13.7.0 → 15.2.0 (PR #51)
- **Selenide**: 7.12.3 → 7.13.0 (PR #51)
- **Maven**: 3.9.9 → 3.9.11 (PR #51)
- **Maven Compiler Plugin**: 3.13.1 → 3.13.0 (updated to 3.14.1 on 2026-01-24)
- **Maven Surefire Plugin**: 3.5.2 → 3.5.4 (PR #51)
- **Scala**: 2.13.17 → 2.13.18 (PR #51)
- **Apache POI**: 5.2.3 → 5.5.1 (PR #51)
- **MSSQL JDBC**: 12.8.2.jre11 → 13.2.0.jre11 (PR #51)
- **TypeScript**: 5.3.3 → 5.9 (PR #51) - All projects (cypress, playwright, vibium, frontend)
- **@types/node**: 20.x → 25.0.0 (PR #51) - All projects
- **Frontend Dependencies**: Bootstrap 5.3.8, React Bootstrap 2.10.10, @testing-library/* updates, ESLint 9.39.2, jsdom 27.3.0 (PR #51)
- **Python Backend**: FastAPI 0.125.0, Uvicorn 0.38.0, Starlette 0.50.0, Pydantic 2.12.5, aiosqlite 0.21.0, httpx 0.28.1, python-dotenv 1.2.1, black 25.12.0, ruff 0.14.9 (PR #51)
- **Python Root**: numpy 2.3.5, structlog 25.5.0, pyright 1.1.407 (PR #51)
- **Python Performance**: Locust 2.42.6, Requests 2.32.4 (adjusted from 2.32.5 for Locust compatibility), matplotlib 3.10.8, pandas 2.3.3 (PR #51, adjusted 2025-12-30)
- **pytest**: >=7.4.0 → 9.0.2 (PR #51)
- **pytest-asyncio**: >=0.21.0 → 1.3.0 (PR #51)
- **pytest-cov**: >=4.1.0 → 7.0.0 (PR #51)
- **Log4j 2**: 2.22.0 → 2.25.3 (Dependabot PR #52)
- **Vitest**: 1.1.0 → 4.0.16 (Dependabot PR #48)
- **Checkstyle Tool**: 12.3.0 → 13.0.0 (Item 5.2, 2026-01-16)
- **PostgreSQL JDBC**: 42.7.8 → 42.7.9 (Item 5.2, 2026-01-16)
- **JSoup**: 1.21.2 → 1.22.1 (Item 5.2, 2026-01-16)
- **Google Cloud Secret Manager**: 2.81.0 → 2.82.0 (Item 5.2, 2026-01-16)
- **ByteBuddy**: 1.18.3 → 1.18.4 (Item 5.2, 2026-01-16)
- **Cucumber Reporting**: 5.10.1 → 5.10.2 (Item 5.2, 2026-01-16)

---

## 🔍 How to Use This Document

### Monthly Review Process

1. **Check for Updates**:
   ```bash
   # Java/Maven
   ./mvnw versions:display-dependency-updates
   
   # Node.js (for each project)
   cd cypress && npm outdated
   cd playwright && npm outdated
   cd vibium && npm outdated
   cd frontend && npm outdated
   
   # Python
   pip list --outdated
   ```

2. **Update This Document**:
   - Update "Latest Stable" column with new versions
   - Change status from `[✅]` to `[⚠️]` if update available
   - Add notes about breaking changes or requirements
   - Update "Last Updated" date

3. **Plan Updates**:
   - Prioritize security patches
   - Group non-breaking updates (patch/minor)
   - Schedule major version updates separately
   - Document breaking changes

4. **Apply Updates**:
   - Create feature branch
   - Apply updates incrementally
   - Test locally
   - Update this document with "Last Updated" dates
   - Commit and create PR

### Quarterly Major Update Review

1. Review all `[⚠️]` items
2. Research breaking changes
3. Create update plan
4. Schedule update window
5. Apply and test

---

## 📝 Notes

- **Selenium Version Alignment**: Client (pom.xml) and Server (CI/CD) versions must match. Currently aligned at **4.55.0** (`env-fe.yml` default).
  - **Validation**: Currently validated via scheduled workflow and manual script execution
  - **✅ Implemented**: Pre-push hook validation catches mismatches before code is pushed (see [Selenium Grid Configuration Guide](../guides/infrastructure/SELENIUM_GRID.md))
- **TypeScript Updates**: Consider updating all projects together for consistency.
- **Python Major Versions**: numpy 2.x has breaking changes - review carefully before updating.
- **Security Patches**: Apply immediately when available.
- **Breaking Changes**: Always review changelogs and migration guides before major version updates.
- **Docker Compose Versions**: Selenium Grid Docker image versions should match `pom.xml` version. Pre-push validation will check this automatically.

---

## 🔗 Related Documents

- Dependency Version Audit (archived) - Comprehensive audit
- Pending Dependency Updates Summary (archived) - Update status
- Next Steps After PR #53 (archived) - Work plan
- [Pre-Pipeline Validation Checklist](./PRE_PIPELINE_VALIDATION.md) - Validation process

---

## 📅 Document Maintenance

- **Created**: 2025-12-20
- **Last Updated**: 2026-12-23
- **Next Review**: 2027-01-01 (recommended)
- **Maintainer**: Development Team

**Remember**: This is a living document. Update it regularly to keep version information current!
