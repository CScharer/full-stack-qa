#!/bin/bash
# Download Safari Grid results from the separate Safari Grid Tests workflow.
# Usage: ./scripts/ci/download-safari-results.sh <dest-parent-dir> [wait-seconds]
#
# Looks up the latest Safari Grid Tests run for GITHUB_SHA (or HEAD_SHA),
# optionally waits for it to finish, and downloads grid-results-safari-dev
# into <dest-parent-dir>/grid-results-safari-dev.
#
# Missing, cancelled, or still-running Safari results are not fatal: the
# caller can build the Allure report without them. A later Safari re-run
# can refresh the combined report.

set -euo pipefail

DEST_PARENT="${1:-}"
WAIT_SECONDS="${2:-0}"
ARTIFACT_NAME="grid-results-safari-dev"
WORKFLOW_NAME="Safari Grid Tests"
SHA="${HEAD_SHA:-${GITHUB_SHA:-}}"

if [ -z "$DEST_PARENT" ]; then
  echo "❌ Error: destination directory is required"
  echo "Usage: $0 <dest-parent-dir> [wait-seconds]"
  exit 1
fi

if [ -z "$SHA" ]; then
  SHA=$(git rev-parse HEAD)
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "⚠️  gh is not available; skipping Safari result download"
  exit 0
fi

echo "🧭 Looking for Safari Grid results"
echo "   Commit: $SHA"
echo "   Wait: ${WAIT_SECONDS}s"
echo "   Destination: ${DEST_PARENT}/${ARTIFACT_NAME}"

find_safari_run() {
  gh run list \
    --workflow "$WORKFLOW_NAME" \
    --commit "$SHA" \
    --limit 20 \
    --json databaseId,status,conclusion,createdAt \
    --jq 'sort_by(.createdAt) | reverse | .[0] // empty'
}

deadline=$((SECONDS + WAIT_SECONDS))
run_json=""

while true; do
  run_json=$(find_safari_run || true)
  if [ -z "$run_json" ]; then
    if [ "$WAIT_SECONDS" -gt 0 ] && [ "$SECONDS" -lt "$deadline" ]; then
      echo "⏳ No Safari Grid Tests run found yet for this commit; waiting..."
      sleep 15
      continue
    fi
    echo "ℹ️  No Safari Grid Tests run found for this commit"
    exit 0
  fi

  run_id=$(echo "$run_json" | jq -r '.databaseId')
  run_status=$(echo "$run_json" | jq -r '.status')
  run_conclusion=$(echo "$run_json" | jq -r '.conclusion // empty')

  echo "   Safari run: $run_id ($run_status${run_conclusion:+ / $run_conclusion})"

  if [ "$run_status" = "completed" ]; then
    break
  fi

  if [ "$WAIT_SECONDS" -gt 0 ] && [ "$SECONDS" -lt "$deadline" ]; then
    echo "⏳ Safari Grid Tests still running; waiting..."
    sleep 15
    continue
  fi

  echo "ℹ️  Safari Grid Tests has not finished; building the report without Safari results"
  exit 0
done

if [ "$run_conclusion" = "cancelled" ] || [ "$run_conclusion" = "skipped" ]; then
  echo "ℹ️  Safari run concluded as $run_conclusion; no results to download"
  exit 0
fi

mkdir -p "${DEST_PARENT}/${ARTIFACT_NAME}"
if gh run download "$run_id" --name "$ARTIFACT_NAME" --dir "${DEST_PARENT}/${ARTIFACT_NAME}"; then
  file_count=$(find "${DEST_PARENT}/${ARTIFACT_NAME}" -type f 2>/dev/null | wc -l | tr -d ' ')
  if [ "$file_count" -gt 0 ]; then
    echo "✅ Downloaded Safari results: $file_count file(s)"
  else
    echo "ℹ️  Safari artifact downloaded but empty"
  fi
else
  echo "ℹ️  Safari run $run_id has no $ARTIFACT_NAME artifact"
fi

exit 0
