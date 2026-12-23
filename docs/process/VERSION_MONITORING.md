# Version Monitoring & Alerting

**Date Created**: 2025-12-20  
**Status**: 📋 Living Document  
**Purpose**: Document version monitoring and alerting capabilities

---

## 🎯 Overview

This document describes the automated version monitoring and alerting system implemented to prevent version drift across the project. For the distinction between **stable** and **latest** versions and a list of known optional updates, see [VERSION_TRACKING.md](./VERSION_TRACKING.md#stable-vs-latest).

---

## 📌 Current version snapshot (2026-12-23)

Live pins from `pom.xml`, Node lockfiles, Python manifests, and Grid images. **Latest** is the current registry stable. Use this table to see what is behind; the full inventory lives in [VERSION_TRACKING.md](./VERSION_TRACKING.md).

<!-- prettier-ignore-start -->
| Area | Component | Current | Latest stable | Behind? |
| -- | -- | -- | -- | -- |
| Runtime | Java / Node / Python | 25 / 26 / 3.14 | 25 / 26 / 3.14 | No |
| Maven | Maven wrapper | 3.10.3 | 3.10.3 | No |
| Maven | Selenium / Grid | 4.55.0 | 4.55.0 | No |
| Maven | Selenide | 7.19.4 | 7.19.4 | No |
| Maven | TestNG (resolved) | 7.12.0 | 7.12.0 | No |
| Maven | JUnit | 6.1.3 | 6.1.3 | No |
| Maven | Cucumber | 8.1.0 | 8.1.0 | No |
| Maven | REST Assured | 7.0.1 | 7.0.1 | No |
| Maven | Hibernate | 7.4.18.Final | 7.4.18.Final | No |
| Maven | Jackson 3 / 2.x | 3.3.1 / 2.23.1 | 3.3.1 / 2.23.1 | No |
| Maven | Netty BOM | 4.2.22.Final | 4.2.22.Final | No |
| Maven | Guava | 33.8.0-jre | 33.8.0-jre | No |
| Maven | OpenTelemetry | 1.69.1 | 1.69.1 | No |
| Maven | HttpClient 5 / HttpCore 5 | 5.7 / 5.5.1 | 5.7 / 5.5.1 | No |
| Maven | org.json | 20261213 | 20261213 | No |
| Maven | Allure Java | 3.2.0 | 3.2.0 | No |
| Maven | allure-maven | 3.2.1 | 3.2.1 | No |
| Maven | H2 | 2.6.260 | 2.6.260 | No |
| Maven | Surefire | 3.7.0 | 3.7.0 | No |
| Node | Allure3 CLI | 3.34.1 | 3.34.1 | No |
| Java | Allure2 CLI | 2.46.2 | 2.46.2 | No |
| Maven | Mockito | 5.25.0 | 5.25.0 | No |
| Maven | WebDriverManager | 6.4.1 | 6.4.1 | No |
| Maven | Gatling / plugin | 3.17.0 / 4.23.0 | 3.17.0 / 4.23.0 | No |
| Node | Playwright | 1.66.1 | 1.66.1 | No |
| Node | Cypress | 16.7.0 | 16.7.0 | No |
| Node | Vibium | 26.11.16 | 26.11.16 | No |
| Node | Next.js | 16.5.3 | 16.5.3 | No |
| Node | TypeScript | 7.1.2 (frontend also aliases TS 6.0.2 API for ESLint) | 7.1.2 | No |
| Node | Vitest | 5.1.2 | 5.1.2 | No |
| Node | jsdom / undici | 31.3.0 / 8.14.1 | 31.3.0 / 8.14.1 | No |
| Node | @types/node | 26.6.12 | 26.6.12 | No |
| Node | Vite / @vitejs/plugin-react | 8.4.5 / 6.4.0 | 8.4.5 / 6.4.0 | No |
| Node | axios / @tanstack/react-query | 1.23.0 / 5.108.9 | 1.23.0 / 5.108.9 | No |
| Node | minimatch override (lock) | 11.0.22 | 11.0.22 | No |
| Node | qs override (Cypress) | 6.17.2 | 6.17.2 | No |
| Node | js-yaml / socket.io-parser (Playwright) | 5.6.1 / 4.2.8 | 5.6.1 / 4.2.8 | No |
| Node | @babel/core override (lock) | 8.1.9 | 8.1.9 | No |
| Node | css-what override | 8.1.0 | 8.1.0 | No |
| Node | parse5 override (Playwright) | 8.1.1 | 8.1.1 | No |
| Node | domutils override (Playwright, via Artillery → cheerio) | 4.1.2 | 4.1.2 | No. Clears 6 high advisories; Cheerio selectors fail on it, so no Artillery `selector` captures |
| Node | cross-spawn lock | 7.1.2 | 8.0.0 | Stay on 7.x |
| Node | ws | Cypress/Playwright **7.5.15**; Vibium/engine.io **8.23.4** | 7.5.15 / 8.23.4 | No |
| Maven | UCanAccess | 5.4.0 | 5.4.0 | No |
| Python | Locust | 2.48.0 | 2.48.0 | No |
| Python | FastAPI / Starlette floors | >=0.168.4 / >=1.11.2 | 0.168.4 / 1.11.2 | No |
| Python | numpy | 2.5.5 | 2.5.5 | No |
| Docker | selenium/hub | 4.55.0 | 4.55.0 | No |
| Docker | Dockerfile npm | npm@latest | latest | No |
<!-- prettier-ignore-end -->

---

## 🔧 Components

### 1. Enhanced Version Validation Script

**Location**: `scripts/quality/validate-dependency-versions.sh`

**Features**:
- Validates Selenium versions across pom.xml and workflow files
- Checks TypeScript and @types/node versions across Node.js projects
- Validates Python requirements files
- **Report Generation**: Supports JSON and CSV report formats

**Usage**:
```bash
# Standard validation (console output only)
./scripts/quality/validate-dependency-versions.sh

# Generate JSON report
./scripts/quality/validate-dependency-versions.sh --report-json --report-file results/report.json

# Generate CSV report
./scripts/quality/validate-dependency-versions.sh --report-csv --report-file results/report.csv
```

**Report Format**:
- **JSON**: Structured data with timestamp, status, errors, warnings, and detailed mismatch information
- **CSV**: Tabular format suitable for spreadsheet analysis

---

### 2. Scheduled GitHub Actions Workflow

**Location**: `.github/workflows/version-monitoring.yml`

**Features**:
- **Scheduled Execution**: Runs daily at 9 AM UTC (3 AM Central Time) - same time as Nightly CI/CD runs
- **Manual Trigger**: Can be triggered manually via `workflow_dispatch`
- **Report Generation**: Automatically generates JSON reports
- **Artifact Storage**: Reports stored as artifacts for 30 days
- **Failure Alerts**: Workflow fails if version mismatches detected

**Accessing Reports**:
1. Go to GitHub Actions tab
2. Select "Version Monitoring (Scheduled)" workflow
3. Click on a completed run
4. Download "version-validation-report" artifact

---

### 3. Git Hooks (Pre-Commit & Pre-Push)

**Location**: `.git/hooks/pre-commit` and `.git/hooks/pre-push` (installed via `scripts/install-git-hooks.sh`)

**Pre-Commit Hook Features**:
- Automatically formats code if code files are being committed (runs `scripts/format-code.sh --skip-compilation --skip-quality-checks`)
- Skips formatting for documentation-only changes (`.md`, `.log`, `.txt`, `.rst`, `.adoc` files)
- **Formatting only**: Prettier, Spotless (imports), Google Java Format
- **No validation**: Checkstyle, PMD, and compilation are skipped (moved to pre-push)
- Fast commits: Documentation-only commits complete in <1 second
- Code commits: Formatting takes 15-30 seconds (no validation overhead)
- Can be bypassed with `git commit --no-verify` (use with caution)

**Pre-Push Hook Features**:
- Automatically validates code if code files are being pushed
- Skips all checks for documentation-only changes
- **All validation**: Runs `scripts/format-code.sh --ci-mode` (Checkstyle & PMD) and `scripts/validate-pre-commit.sh` (compilation, Node.js, TypeScript, GitHub Actions, Shell scripts, security)
- **Version validation**: Runs `scripts/quality/validate-dependency-versions.sh` to check Selenium version alignment (✅ implemented - see [Selenium Grid Configuration Guide](../guides/infrastructure/SELENIUM_GRID.md))
- **No formatting**: Code is already formatted in pre-commit hook
- Validates GitHub Actions workflow files using `actionlint`
- Ensures code quality before reaching main branch (15-30 seconds, faster than before)
- Can be bypassed with `git push --no-verify` (use with caution)

**✅ Implemented Enhancement**: Pre-push version validation is now active and catches Selenium version mismatches before code is pushed. It validates:
- ✅ Selenium version alignment between `pom.xml` and workflow files
- ✅ Docker Compose file versions (selenium/hub, selenium/node-* images)
- ✅ Fails push if versions don't match

**Installation**:
```bash
./scripts/utils/install-git-hooks.sh
```

**Uninstallation**:
```bash
rm .git/hooks/pre-commit
rm .git/hooks/pre-push
```

---

## 📊 Monitoring Workflow

### Daily Automated Checks

1. **Scheduled Run**: GitHub Actions workflow runs daily at 9 AM UTC (3 AM Central Time) - same time as Nightly CI/CD runs
2. **Validation**: Executes version validation script
3. **Report Generation**: Creates JSON report with results
4. **Artifact Storage**: Uploads report as artifact (retained 30 days)
5. **Failure Detection**: Workflow fails if mismatches found
6. **Notification**: GitHub sends notification if workflow fails

### Manual Checks

You can manually trigger the monitoring workflow:
1. Go to GitHub Actions
2. Select "Version Monitoring (Scheduled)"
3. Click "Run workflow"
4. Select branch and click "Run workflow"

Or run locally:
```bash
./scripts/quality/validate-dependency-versions.sh --report-json --report-file results/report.json
```

---

## 🚨 Alerting

### Current Alerting Mechanisms

1. **GitHub Actions Workflow Failure**: 
   - Workflow fails if version mismatches detected
   - GitHub sends email notification to repository maintainers
   - Visible in GitHub Actions dashboard

2. **Pre-Push Hook** (Current):
   - Blocks push if code quality validation fails
   - Provides immediate feedback to developers
   - Can be bypassed with `--no-verify` flag

3. **Pre-Push Version Validation** (implemented — see pre-push hook above):
   - Blocks push when version mismatches are detected
   - Validates Selenium versions across config files
   - See [Selenium Grid Configuration Guide](../guides/infrastructure/SELENIUM_GRID.md) for details

### Future Enhancements (Optional)

- GitHub Issues: Automatically create issues when mismatches detected
- Slack/Discord Integration: Send alerts to team channels
- Dashboard: Web-based dashboard for version status visualization
- Email Reports: Periodic email summaries of version status

---

## 📝 Report Structure

### JSON Report Example

```json
{
  "timestamp": "2025-12-20T02:00:00Z",
  "status": "success",
  "errors": 0,
  "warnings": 0,
  "selenium": {
    "pom_version": "4.54.0",
    "workflow_version": "4.54.0",
    "match": true
  },
  "mismatches": [],
  "warnings_list": []
}
```

### CSV Report Example

```csv
timestamp,status,errors,warnings,selenium_pom_version,selenium_workflow_version,selenium_match,mismatches,warnings_list
2025-12-20T02:00:00Z,success,0,0,4.54.0,4.54.0,true,,
```

---

## 🔗 Related Documents

- [Version Tracking](VERSION_TRACKING.md) - Full current vs latest inventory (Java **25**, Node **26**, Python **3.14**, Maven **3.10.3**, Selenium **4.55.0**, Selenide **7.19.4**, TestNG resolved **7.12.0**, Hibernate **7.4.18**, Cucumber **8.1.0**, REST Assured **7.0.1**, Jackson **3.3.1** / 2.x **2.23.1**, Netty **4.2.22**, JSoup **1.24.1**, org.json **20261213**, Vite **8.4.5**, TypeScript **7.1.2**, Next **16.5.3**, Playwright **1.66.1**, Cypress **16.7.0**, Vibium **26.11.16**, Guava **33.8.0-jre**, OpenTelemetry **1.69.1**, Vitest **5.1.2**, Locust **2.48.0**, FastAPI floor **>=0.168.4**, numpy **2.5.5**, pandas **3.1.2**, Allure Java **3.2.0**, Allure3 CLI **3.34.1**, Allure2 CLI **2.46.2**, npm overrides including **minimatch ^11.0.22** / Cypress **cross-spawn ^7.1.2** / **ws ^7.5.15** / **undici ^8.14.1** / **qs 6.17.2** / **joi ^17.13.9** / **csv-parse ^7.0.3** / **parse5 ^8.1.1** / js-yaml **^5.6.1** / brace-expansion **^5.1.2** / postcss **8.5.34** / sharp **0.35.6** / Playwright **css-what ^8.1.0**; vibium `ws` lock **8.23.3**; last doc refresh 2026-12-23)
- [Pre-Pipeline Validation](PRE_PIPELINE_VALIDATION.md) - Local validation checklist
- Next Steps After PR #53 (archived) - Work plan and status

---

## 🛠️ Maintenance

### Updating Monitoring Schedule

Edit `.github/workflows/version-monitoring.yml`:
```yaml
schedule:
  - cron: '0 9 * * *'  # Change time as needed (currently 9 AM UTC, same as Nightly CI/CD runs)
```

### Adding New Version Checks

Edit `scripts/quality/validate-dependency-versions.sh` to add new validation phases.

### Customizing Alerts

Modify the workflow's "Comment on Issues" step to integrate with your notification system.

---

**Last Updated**: 2026-12-23
