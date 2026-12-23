# Artillery + Playwright Load Testing

This directory contains Artillery configuration and scenarios for browser-based load testing using Playwright.

## Structure

```
artillery/
├── config/              # Environment-specific configurations
│   ├── dev.yml         # Development environment
│   ├── test.yml        # Test environment
│   └── prod.yml        # Production environment (use with caution)
├── scenarios/          # Load test scenario definitions
│   ├── homepage-load.yml
│   ├── applications-flow.yml
│   └── integration-flow.yml
└── processors/         # Playwright browser interaction scripts
    ├── homepage-processor.js
    └── applications-processor.js
```

## Usage

Artillery 2.0.34 expects the older `js-yaml` and `csv-parse` APIs. The Playwright package overrides those dependencies for security, so the load-test scripts start Artillery through `artillery/compat-register.mjs`. That loader maps `safeLoad`, `safeLoadAll`, and `safeDump` onto the current `js-yaml` API and exposes `csv-parse` as a callable default export.

CI runs the same loader from `scripts/ci/run-artillery-tests.sh`.

### Run a specific scenario:
```bash
cd playwright
npm run load:test -- artillery/scenarios/homepage-load.yml
```

### Run all scenarios:
```bash
npm run load:test:all
```

### Run with specific environment:
```bash
node --import ./artillery/compat-register.mjs ./node_modules/artillery/bin/run run artillery/scenarios/homepage-load.yml --config artillery/config/dev.yml
```

## Configuration

Each environment config file (`config/*.yml`) defines:
- Target URL
- Load phases (warm-up, sustained load, cool-down)
- Browser settings
- Processor scripts

## Scenarios

Each scenario file (`scenarios/*.yml`) defines:
- Test flow
- User weights
- Think times
- Custom variables

**Do not use `capture` or `match` with a `selector`.** `playwright/package.json` overrides `domutils` to **4.x** to clear security advisories, and Cheerio (which Artillery uses for selectors) fails on it with `adapter.isTag is not a function`. Use `json` captures, or read the page from a processor with Playwright. See [Security Vulnerabilities](../../docs/process/VERSION_TRACKING.md#current-status-as-of-2026-12-23).

## Processors

Each processor file (`processors/*.js`) contains:
- Playwright browser interactions
- Core Web Vitals tracking
- Custom metrics collection
- Error handling

The applications processor calls `done()` only when Artillery passes a callback. Newer Artillery versions may omit that callback.

## Integration with Existing Tests

This setup is designed to:
- ✅ Reuse existing Playwright page objects (from `tests/pages/`)
- ✅ Maintain separation between functional and load tests
- ✅ Share test logic where appropriate
- ✅ Run independently or integrated with CI/CD

## Next Steps

1. Review the structure and configuration files
2. Install Artillery dependencies: `npm install`
3. Run a test scenario to verify setup
4. Integrate with CI/CD pipeline (optional)

