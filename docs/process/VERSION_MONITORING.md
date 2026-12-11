# Version Monitoring & Alerting

**Date Created**: 2025-12-20  
**Status**: 📋 Living Document  
**Purpose**: Document version monitoring and alerting capabilities

---

## 🎯 Overview

This document describes the automated version monitoring and alerting system implemented to prevent version drift across the project. For the distinction between **stable** and **latest** versions and a list of known optional updates, see [VERSION_TRACKING.md](./VERSION_TRACKING.md#stable-vs-latest).

---

## 📌 Current version snapshot (2026-12-11)

Live pins from `pom.xml`, Node lockfiles, Python manifests, and Grid images. **Latest** is the current registry stable. Use this table to see what is behind; the full inventory lives in [VERSION_TRACKING.md](./VERSION_TRACKING.md).

<!-- prettier-ignore-start -->
| Area | Component | Current | Latest stable | Behind? |
| -- | -- | -- | -- | -- |
| Maven | Maven wrapper | 3.9.16 | 3.10.2 | Stay on 3.9.x; latest 3.x is **3.10.2** |
| Maven | Selenium / Grid | 4.54.0 | 4.54.0 | No |
| Maven | Selenide | 7.19.3 | 7.19.3 | No |
| Maven | TestNG (resolved) | 7.12.0 | 7.12.0 | No |
| Maven | JUnit | 6.1.3 | 6.1.3 | No |
| Maven | Cucumber | 7.34.9 | 8.1.0 | Yes (8.x deferred) |
| Maven | REST Assured | 6.3.0 | 7.0.0 | Yes (7.x review) |
| Maven | Jackson 3 / 2.x | 3.3.0 / 2.23.0 | 3.3.0 / 2.23.0 | No |
| Maven | Netty BOM | 4.2.21.Final | 4.2.21.Final | No |
| Maven | Guava | 33.8.0-jre | 33.8.0-jre | No |
| Maven | OpenTelemetry | 1.68.0 | 1.68.0 | No |
| Maven | HttpClient 5 / HttpCore 5 | 5.6.5 / 5.5 | 5.6.5 / 5.5 | No |
| Maven | org.json | 20260814 | 20260814 | No |
| Maven | Allure2 Java | 2.35.6 | 3.2.0 | Yes (stay on 2.x) |
| Node | Allure3 CLI | 3.33.0 | 3.33.0 | No |
| Java | Allure2 CLI | 2.46.2 | 2.46.2 | No |
| Maven | Mockito | 5.25.0 | 5.25.0 | No |
| Maven | WebDriverManager | 6.4.1 | 6.4.1 | No |
| Maven | Gatling / plugin | 3.16.1 / 4.22.4 | 3.16.1 / 4.22.4 | No |
| Node | Playwright | 1.66.0 | 1.66.0 | No |
| Node | Cypress | 15.21.2 | 16.5.0 | Yes (16.x deferred) |
| Node | Vibium | 26.11.16 | 26.11.16 | No |
| Node | Next.js | 16.5.0 | 16.5.0 | No |
| Node | TypeScript | 6.0.3 | 7.0.2 | Yes (TS 7 deferred) |
| Node | Vitest | 4.1.12 | 5.1.2 | Yes (5.x deferred) |
| Node | @types/node | 26.6.11 | 26.6.11 | No |
| Node | Vite | 8.4.1 | 8.4.1 | No |
| Node | minimatch override | 11.0.10 | 11.0.10 | No |
| Node | css-what override | 8.1.0 | 8.1.0 | No |
| Node | cross-spawn lock | 7.1.2 | 8.0.0 | Stay on 7.x |
| Node | ws | Cypress/Playwright **7.5.14**; Vibium/engine.io **8.23.1** | 7.5.14 / 8.23.1 | No |
| Python | Locust | 2.48.0 | 2.48.0 | No |
| Python | FastAPI floor | >=0.165.2 | 0.165.2 | No |
| Python | numpy | 2.5.5 | 2.5.5 | No |
| Docker | selenium/hub | 4.54.0 | 4.54.0 | No |
| Docker | Dockerfile npm | npm@11 | 12+ | Stay on 11 with Node 20 |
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

- [Version Tracking](VERSION_TRACKING.md) - Full current vs latest inventory (Selenium **4.54.0**, Selenide **7.19.3**, TestNG resolved **7.12.0**, Jackson **3.3.0** / 2.x **2.23.0**, Netty **4.2.21**, JSoup **1.24.1**, org.json **20260814**, Vite **8.4.1**, TypeScript **6.0.3** (TS 7 deferred), Next **16.5.0**, Playwright **1.66.0**, Cypress **15.21.2**, Vibium **26.11.16**, Guava **33.8.0-jre**, OpenTelemetry **1.68.0**, Vitest **4.1.12**, Locust **2.48.0**, FastAPI floor **>=0.165.2**, numpy **2.5.5**, pandas **3.1.2**, Allure3 CLI **3.33.0**, Allure2 CLI **2.46.2**, npm overrides including **minimatch ^11.0.10** / Cypress **cross-spawn ^7.1.2** / **ws ^7.5.14** / **undici ^7.30.5** / **qs 6.17.1** / **joi ^17.13.9** / **csv-parse ^7.0.3** / js-yaml **^5.5.1** / brace-expansion **^5.1.2** / postcss **8.5.34** / sharp **0.35.6** / Playwright **css-what ^8.1.0**; vibium `ws` lock **8.23.1**; last doc refresh 2026-12-11)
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

**Last Updated**: 2026-12-11
