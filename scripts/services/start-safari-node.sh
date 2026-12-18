#!/bin/bash
# scripts/services/start-safari-node.sh
# Safari Selenium Node Starter (macOS only)
#
# Purpose: Run Safari on this Mac as part of a Selenium Grid. Selenium has no Safari Docker image;
#          Safari only runs on macOS through Apple's safaridriver.
#
# Usage:
#   ./scripts/services/start-safari-node.sh [hub|standalone]
#
# Modes:
#   hub         (default) Register a Safari node with the Docker Grid hub from docker-compose.yml
#               (http://localhost:4444). Start the hub first:
#                 docker-compose up -d selenium-hub
#   standalone  Run a Safari-only Grid on port 4444 (no Docker; used by the macOS CI job).
#
# Environment variables:
#   SELENIUM_VERSION          Selenium Server version (default: 4.55.0, same as the Docker Grid)
#   SAFARI_HUB_URL            Hub URL in hub mode (default: http://localhost:4444)
#   SAFARI_NODE_PORT          Node port in hub mode (default: 5555)
#   SAFARI_NODE_EXTERNAL_URL  URL the hub uses to reach this node
#                             (default: http://host.docker.internal:$SAFARI_NODE_PORT, because the
#                             hub runs in Docker)
#   SELENIUM_SERVER_DIR       Where the Selenium Server jar is cached
#                             (default: ~/.cache/selenium-server)
#
# Prerequisites (one time):
#   sudo safaridriver --enable    # Allows remote automation in Safari
#
# Notes:
#   - Safari allows one session at a time and has no headless mode; a Safari window opens while
#     tests run. Use run-maven-tests.sh with browser safari, which adds -Dbrowser=safari and
#     -Dsurefire.parallel=none (one test class at a time).
#   - The script runs in the foreground; stop it with Ctrl+C.

set -euo pipefail

MODE="${1:-hub}"
SELENIUM_VERSION="${SELENIUM_VERSION:-4.55.0}"
SAFARI_HUB_URL="${SAFARI_HUB_URL:-http://localhost:4444}"
SAFARI_NODE_PORT="${SAFARI_NODE_PORT:-5555}"
SAFARI_NODE_EXTERNAL_URL="${SAFARI_NODE_EXTERNAL_URL:-http://host.docker.internal:${SAFARI_NODE_PORT}}"
SELENIUM_SERVER_DIR="${SELENIUM_SERVER_DIR:-$HOME/.cache/selenium-server}"
JAR="${SELENIUM_SERVER_DIR}/selenium-server-${SELENIUM_VERSION}.jar"

if [ "$(uname -s)" != "Darwin" ]; then
    echo "❌ Safari only runs on macOS"
    exit 1
fi
if [ ! -x /usr/bin/safaridriver ]; then
    echo "❌ /usr/bin/safaridriver not found (it ships with Safari)"
    exit 1
fi
if ! command -v java >/dev/null 2>&1; then
    echo "❌ java not found on PATH (Selenium Server needs Java 11+)"
    exit 1
fi
case "$MODE" in
    hub|standalone) ;;
    *)
        echo "Usage: $0 [hub|standalone]"
        exit 1
        ;;
esac

if [ ! -f "$JAR" ]; then
    echo "📥 Downloading Selenium Server ${SELENIUM_VERSION}..."
    mkdir -p "$SELENIUM_SERVER_DIR"
    curl -fsSL --retry 3 -o "${JAR}.tmp" \
        "https://github.com/SeleniumHQ/selenium/releases/download/selenium-${SELENIUM_VERSION}/selenium-server-${SELENIUM_VERSION}.jar"
    mv "${JAR}.tmp" "$JAR"
fi

echo "🧭 Safari $(defaults read /Applications/Safari.app/Contents/Info CFBundleShortVersionString 2>/dev/null || echo '(version unknown)')"
echo "   If sessions fail with 'Allow remote automation', run once: sudo safaridriver --enable"

if [ "$MODE" = "standalone" ]; then
    echo "🚀 Starting Safari-only Grid on http://localhost:4444"
    exec java -jar "$JAR" standalone -I safari --max-sessions 1 --port 4444
fi

echo "🚀 Registering Safari node with ${SAFARI_HUB_URL} (reachable at ${SAFARI_NODE_EXTERNAL_URL})"
exec java -jar "$JAR" node \
    --hub "$SAFARI_HUB_URL" \
    -I safari \
    --max-sessions 1 \
    --port "$SAFARI_NODE_PORT" \
    --external-url "$SAFARI_NODE_EXTERNAL_URL"
