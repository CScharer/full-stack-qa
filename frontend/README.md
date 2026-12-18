# Frontend Application

This is a [Next.js](https://nextjs.org) project (App Router) with **TypeScript 7.1** and [Vitest](https://vitest.dev/) **5.1.x** (via [Vite](https://vite.dev/) **8.x**) for unit and component tests. It provides the user interface for the job search application.

> **Note:** TypeScript **7** runs side-by-side with TypeScript **6**, following the [Next.js ESLint "With TypeScript 7" setup](https://nextjs.org/docs/app/api-reference/config/eslint). `@typescript/native` (`npm:typescript@^7.1.2`) provides `tsc` (TS 7). `typescript` is aliased to `npm:@typescript/typescript6` (provides `tsc6`), because `typescript-eslint` / `eslint-config-next` still need the TS 6 compiler API (peer `<6.1.0`). Do not replace the `typescript` alias with TS 7 — ESLint config loading fails. See [VERSION_TRACKING.md](../docs/process/VERSION_TRACKING.md).

## Getting Started

### Prerequisites

- **Node.js** 22+, 26 LTS recommended (Vitest 5 / jsdom 31 do not support odd-numbered releases; aligned with the main `full-stack-qa` repo; see root [README.md](../README.md))
- **npm** 9+

### Development

First, run the development server:

```bash
npm run dev
```

Open [http://localhost:3003](http://localhost:3003) with your browser to see the result.

The page auto-updates as you edit the file.

## Testing

### Running Tests

```bash
# Run all tests (functional + snapshot)
npm test

# Run tests in watch mode
npm run test:watch

# Run tests with coverage
npm run test:coverage

# Run tests in UI mode (interactive)
npm run test:ui
```

### Snapshot Tests

The frontend includes comprehensive snapshot tests to catch unintended UI changes.

#### Running Snapshot Tests

```bash
# Run all snapshot tests
npm test -- __tests__/**/*.snapshot.test.tsx

# Run specific snapshot test file
npm test -- __tests__/components/ui/Button.snapshot.test.tsx

# Update snapshots after intentional UI changes
npm test -- -u

# Update specific snapshot file
npm test -- __tests__/components/ui/Button.snapshot.test.tsx -u
```

#### Snapshot Test Coverage

- **UI Components**: 23 snapshot tests (Button, Input, Error, Loading)
- **Complex Components**: 19 snapshot tests (Sidebar, StatusBar, EntitySelect, EntityCreateModal)
- **Page Components**: 23 snapshot tests (all main pages)
- **Total**: 65 snapshot tests

#### Snapshot Files

- Snapshot files are auto-generated in `__snapshots__/` directories
- Commit snapshots to version control
- Review snapshot changes in PRs before accepting
- Update snapshots when making intentional UI changes

### Test Structure

```
frontend/
├── __tests__/
│   ├── components/
│   │   ├── ui/                    # UI component tests
│   │   └── __snapshots__/         # Snapshot files
│   ├── pages/                      # Page component tests
│   └── __mocks__/                  # Mock data
├── vitest.config.ts                # Vitest configuration
└── vitest.setup.ts                 # Test setup
```

## Learn More

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API
- [Vite Documentation](https://vite.dev/guide/) - dev server and test runner base (Vitest uses Vite 8.x in this project)
- [Vitest Documentation](https://vitest.dev/) - testing framework
- [TypeScript Documentation](https://www.typescriptlang.org/docs/) - TypeScript 7
- [React Testing Library](https://testing-library.com/docs/react-testing-library/intro/) - component testing
