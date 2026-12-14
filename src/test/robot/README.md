# Robot Framework Tests

This directory contains Robot Framework test files (.robot) for the full-stack-qa framework.

## Prerequisites

- Java 21+
- Python 3.13+ (for Robot Framework)
- Maven, when running through the `robot` profile

## Installation

### Install Robot Framework
```bash
pip install robotframework
pip install robotframework-seleniumlibrary
pip install robotframework-requests
```

## Running Tests

### Via Maven
The `robot` profile skips the Robot Framework Maven plugin. Plugin 2.1.0 runs through Jython by default and passes `--xunitskipnoncritical`, which Robot Framework 7 rejects. The profile runs the installed Python 3 Robot Framework instead:

```bash
# Run all Robot Framework tests
./mvnw test -Probot

# Run a specific test file
./scripts/tests/frameworks/run-robot-tests.sh HomePageTests.robot
```

### Via Robot Framework CLI
```bash
# Run all tests
python3 -m robot --outputdir target/robot-reports src/test/robot/

# Run specific test file
python3 -m robot --outputdir target/robot-reports src/test/robot/HomePageTests.robot

# Run with specific browser
python3 -m robot --variable BROWSER:firefox src/test/robot/HomePageTests.robot
```

When `SELENIUM_REMOTE_URL` is set, `Common.robot` rewrites a localhost or `127.0.0.1` base URL so the Grid container can reach the host application. GitHub Actions uses `172.17.0.1`. Other remote runs use `host.docker.internal`. Non-local URLs are left unchanged.

## Test Structure

- `*.robot` files contain test cases, keywords, and variables
- Tests are organized by functionality (UI tests, API tests, etc.)

## Configuration

The `robot` profile in `pom.xml` runs:

```bash
python3 -m robot --outputdir target/robot-reports --loglevel INFO src/test/robot
```

Reports are written to `target/robot-reports/`.

