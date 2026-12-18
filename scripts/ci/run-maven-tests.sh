#!/bin/bash
# scripts/ci/run-maven-tests.sh
# Maven Test Runner
#
# Purpose: Run one JUnit Platform test suite (com.cjs.qa.suites) in CI/CD pipeline
#
# Usage:
#   ./scripts/ci/run-maven-tests.sh <ENVIRONMENT> <SUITE> [RETRY_COUNT] [BROWSER] [ADDITIONAL_ARGS...]
#
# Parameters:
#   ENVIRONMENT     Test environment: dev, test, or prod
#   SUITE           Suite class or short name (e.g., SmokeSuite, smoke, mobile-browser).
#                   Old names such as testng-smoke-suite.xml are still accepted.
#   RETRY_COUNT     Number of retries for failed tests (default: 1)
#   BROWSER         Browser name for browser-specific tests (optional: chrome, firefox, edge, safari;
#                   safari also sets -Dsurefire.parallel=none)
#   ADDITIONAL_ARGS Additional Maven arguments (optional, passed directly to Maven)
#
# Examples:
#   ./scripts/ci/run-maven-tests.sh dev SmokeSuite
#   ./scripts/ci/run-maven-tests.sh test grid 2 chrome
#   ./scripts/ci/run-maven-tests.sh dev ci 1 firefox -Dcustom.property=value
#
# Description:
#   This script runs Maven tests using a JUnit Platform suite class with support for:
#   - Environment-specific configuration
#   - Test retry logic
#   - Browser-specific test execution
#   - Custom Maven properties
#
# Dependencies:
#   - Maven wrapper (./mvnw)
#   - Java 25+
#   - Suite classes in src/test/java/com/cjs/qa/suites/
#   - Selenium Grid (for browser tests)
#
# Output:
#   - Test results in target/surefire-reports/
#   - Allure results in target/allure-results/ (if configured)
#   - Exit code: 0 on success, non-zero on failure
#
# Notes:
#   - Used in CI/CD pipeline for test execution
#   - Supports retry logic for flaky tests
#   - Browser parameter sets Dbrowser Maven property
#   - Additional args are passed directly to Maven
#
# Last Updated: December 2026

set -e

# Parse arguments
ENVIRONMENT=${1:-dev}
SUITE_FILE=${2:-SmokeSuite}
RETRY_COUNT=${3:-1}
BROWSER=${4:-}
ADDITIONAL_ARGS="${@:5}"  # All remaining arguments

# Validate required arguments
if [ -z "$ENVIRONMENT" ] || [ -z "$SUITE_FILE" ]; then
  echo "❌ Error: Environment and suite file are required"
  echo "Usage: $0 <environment> <suite-file> [retry-count] [browser] [additional-args...]"
  exit 1
fi

# Resolve the JUnit Platform suite class (src/test/java/com/cjs/qa/suites/<Name>Suite.java).
# Accepts "SmokeSuite", "smoke", or the pre-Surefire-3.6 name "testng-smoke-suite.xml".
SUITE_SLUG="$SUITE_FILE"
SUITE_SLUG="${SUITE_SLUG#testng-}"
SUITE_SLUG="${SUITE_SLUG%-suite.xml}"
if [[ "$SUITE_SLUG" == *Suite ]]; then
  SUITE_CLASS="$SUITE_SLUG"
else
  SUITE_CLASS="$(echo "$SUITE_SLUG" | awk -F- '{for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2)}')Suite"
fi
SUITE_SOURCE="src/test/java/com/cjs/qa/suites/${SUITE_CLASS}.java"

if [ ! -f "$SUITE_SOURCE" ]; then
  echo "❌ Error: Suite class not found for '$SUITE_FILE'"
  echo "   Looked for: $SUITE_SOURCE"
  echo "   Available: $(ls src/test/java/com/cjs/qa/suites/ | sed 's/\.java$//' | tr '\n' ' ')"
  exit 1
fi

# Solution 1: Reuse compiled classes from build-and-compile job if available
# The artifact is uploaded as "path: target/" and downloaded to "path: pre-compiled-classes"
# GitHub Actions behavior: When you upload a directory, it preserves the directory structure
# So "path: target/" uploaded and downloaded to "pre-compiled-classes" creates: pre-compiled-classes/target/
if [ -d "pre-compiled-classes" ]; then
  echo "🔍 Checking for pre-compiled classes..."
  
  # Debug: Show actual structure (first 3 levels)
  echo "   Artifact directory structure:"
  find pre-compiled-classes -maxdepth 3 -type d 2>/dev/null | head -15 | sed 's/^/      /' || echo "      (empty or not accessible)"
  
  # Check for target subdirectory (most likely - GitHub Actions preserves directory structure)
  if [ -d "pre-compiled-classes/target" ] && [ -d "pre-compiled-classes/target/classes" ] && [ -n "$(ls -A pre-compiled-classes/target/classes 2>/dev/null)" ]; then
    echo "✅ Found pre-compiled classes from build-and-compile job (target/ structure)"
    echo "📦 Reusing compiled classes to skip compilation..."
    chmod +x scripts/ci/reuse-or-compile.sh
    ./scripts/ci/reuse-or-compile.sh "pre-compiled-classes/target"
  # Fallback: Check for direct classes (in case structure is flattened during upload)
  elif [ -d "pre-compiled-classes/classes" ] && [ -n "$(ls -A pre-compiled-classes/classes 2>/dev/null)" ]; then
    echo "✅ Found pre-compiled classes (flattened structure)"
    echo "📦 Reusing compiled classes to skip compilation..."
    mkdir -p target
    # Copy main classes
    cp -r pre-compiled-classes/classes target/ 2>/dev/null || {
      echo "⚠️  Failed to copy classes, will compile"
    }
    # Copy test classes if available
    if [ -d "pre-compiled-classes/test-classes" ] && [ -n "$(ls -A pre-compiled-classes/test-classes 2>/dev/null)" ]; then
      cp -r pre-compiled-classes/test-classes target/ 2>/dev/null || true
    fi
    # Verify we have the essential compiled classes
    if [ -d "target/classes" ] && [ -n "$(ls -A target/classes 2>/dev/null)" ]; then
      echo "✅ Successfully reused compiled classes"
      # Touch class files AND target directory to make them appear newer than sources
      # This prevents Maven's incremental compilation from detecting changes
      touch target/classes 2>/dev/null || true
      find target/classes -type f -name "*.class" -exec touch {} \; 2>/dev/null || true
      if [ -d "target/test-classes" ] && [ -n "$(ls -A target/test-classes 2>/dev/null)" ]; then
        touch target/test-classes 2>/dev/null || true
        find target/test-classes -type f -name "*.class" -exec touch {} \; 2>/dev/null || true
        # Touch test source files to make them appear older than compiled classes
        # This prevents Maven from detecting them as changed
        # Find a class file to use as timestamp reference
        REF_CLASS=$(find target/test-classes -type f -name "*.class" | head -1)
        if [ -n "$REF_CLASS" ] && [ -f "$REF_CLASS" ]; then
          find src/test/java -type f -name "*.java" -exec touch -r "$REF_CLASS" {} \; 2>/dev/null || true
        fi
      fi
      # Also copy maven-status to prevent dependency checking
      if [ -d "pre-compiled-classes/maven-status" ]; then
        mkdir -p target/maven-status
        cp -r pre-compiled-classes/maven-status/* target/maven-status/ 2>/dev/null || true
        # Ensure maven-status timestamps are updated
        find target/maven-status -type f -exec touch {} \; 2>/dev/null || true
      fi
      echo "   Updated timestamps - compilation will be skipped"
    else
      echo "⚠️  Classes incomplete, will compile"
    fi
  else
    echo "ℹ️  Artifact downloaded but no compiled classes found, will compile during test execution"
    echo "   Debug: Full directory tree (first 20 lines):"
    find pre-compiled-classes -type f -o -type d 2>/dev/null | head -20 | sed 's/^/      /' || echo "      (directory empty or not accessible)"
  fi
else
  echo "ℹ️  No pre-compiled classes found, will compile during test execution"
  echo "   (This is expected if artifact download failed or build-and-compile job didn't run)"
fi

# Build Maven command
# Solution 2: Skip checkstyle, formatting, and JMeter since they already run in dedicated jobs
MAVEN_CMD="./mvnw -ntp test"
MAVEN_CMD="$MAVEN_CMD -Dtest.environment=$ENVIRONMENT"
MAVEN_CMD="$MAVEN_CMD -Dtest.retry.max.count=$RETRY_COUNT"
# CRITICAL (has bitten CI/Dependabot before): -Dtest must name only the suite class. Without it,
# Surefire discovers every class under src/test/java/com/cjs/qa (utilities, gt, AtlassianTests,
# etc.) and runs them in the same job. See docs/guides/infrastructure/SUREFIRE_SUITE_SCOPING.md.
MAVEN_CMD="$MAVEN_CMD -Dtest=$SUITE_CLASS"

# Skip compilation if we successfully reused classes
if [ -d "target/classes" ] && [ -n "$(ls -A target/classes 2>/dev/null)" ] && [ -d "target/test-classes" ] && [ -n "$(ls -A target/test-classes 2>/dev/null)" ]; then
  echo "   Skipping compilation phases (classes already available)"
  MAVEN_CMD="$MAVEN_CMD -Dmaven.compiler.skip=true"
fi

# Skip checkstyle (runs in code-quality-analysis job)
MAVEN_CMD="$MAVEN_CMD -Dcheckstyle.skip=true"
# Skip formatting plugins (fmt-maven-plugin runs during format goal, not test)
MAVEN_CMD="$MAVEN_CMD -Dfmt.skip=true"
# Skip JMeter configuration (not needed for test execution)
# Note: JMeter plugin may not support skip, but we try anyway
MAVEN_CMD="$MAVEN_CMD -Djmeter.skip=true"

# Add browser parameter if provided
if [ -n "$BROWSER" ]; then
  MAVEN_CMD="$MAVEN_CMD -Dbrowser=$BROWSER"
fi
# safaridriver allows only one session per Mac, so Safari runs test classes one at a time
if [ "$BROWSER" = "safari" ]; then
  MAVEN_CMD="$MAVEN_CMD -Dsurefire.parallel=none"
fi

# Add additional arguments if provided
if [ -n "$ADDITIONAL_ARGS" ]; then
  MAVEN_CMD="$MAVEN_CMD $ADDITIONAL_ARGS"
fi

# Execute Maven command
echo "🚀 Running Maven tests..."
echo "   Environment: $ENVIRONMENT"
echo "   Suite: $SUITE_CLASS"
echo "   Retry Count: $RETRY_COUNT"
[ -n "$BROWSER" ] && echo "   Browser: $BROWSER"
[ -n "$ADDITIONAL_ARGS" ] && echo "   Additional Args: $ADDITIONAL_ARGS"
echo "   Optimizations: Checkstyle skipped (already run in code-quality-analysis job)"
echo "   Suite scoping: -Dtest=$SUITE_CLASS (only the classes the suite selects)"
echo ""

# mvnw downloads the Maven distribution with a single wget/curl and no retry, so a Maven Central
# 429 fails the job before any test runs (.mvn/maven.config retries only cover artifact downloads)
for attempt in 1 2 3 4 5; do
  if ./mvnw -q --version >/dev/null 2>&1; then
    break
  fi
  if [ "$attempt" -eq 5 ]; then
    echo "❌ Could not download Maven through ./mvnw after 5 attempts"
    exit 1
  fi
  delay=$((attempt * 20))
  echo "⚠️  ./mvnw could not download Maven (attempt $attempt/5); retrying in ${delay}s..."
  sleep "$delay"
done

eval $MAVEN_CMD

