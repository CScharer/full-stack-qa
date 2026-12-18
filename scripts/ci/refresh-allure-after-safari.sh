#!/bin/bash
# Refresh the combined Allure report after a Safari Grid Tests run.
# Usage: ./scripts/ci/refresh-allure-after-safari.sh
#
# If the matching Selenium Grid CI/CD Pipeline run is still going, this is a
# no-op: the combined Allure job waits for Safari and downloads the results.
# If that pipeline has already finished, re-run its combined Allure job so the
# report picks up the latest Safari results for this commit.

set -euo pipefail

SHA="${HEAD_SHA:-${GITHUB_SHA:-}}"
PIPELINE_WORKFLOW="Selenium Grid CI/CD Pipeline"
ALLURE_JOB_NAME="Combined Allure Report (All Environments)"

if [ -z "$SHA" ]; then
  SHA=$(git rev-parse HEAD)
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "⚠️  gh is not available; cannot refresh the Allure report"
  exit 0
fi

echo "🔄 Refreshing Allure report with Safari results"
echo "   Commit: $SHA"

pipeline_json=$(gh run list \
  --workflow "$PIPELINE_WORKFLOW" \
  --commit "$SHA" \
  --limit 20 \
  --json databaseId,status,conclusion,createdAt \
  --jq 'sort_by(.createdAt) | reverse | .[0] // empty' || true)

if [ -z "$pipeline_json" ]; then
  echo "ℹ️  No CI pipeline run found for this commit"
  exit 0
fi

pipeline_id=$(echo "$pipeline_json" | jq -r '.databaseId')
pipeline_status=$(echo "$pipeline_json" | jq -r '.status')
echo "   Pipeline run: $pipeline_id ($pipeline_status)"

if [ "$pipeline_status" != "completed" ]; then
  echo "ℹ️  Pipeline is still running; combined Allure will pick up Safari results"
  exit 0
fi

job_id=$(gh run view "$pipeline_id" --json jobs --jq ".jobs[] | select(.name == \"$ALLURE_JOB_NAME\") | .databaseId" | head -1)

if [ -z "$job_id" ]; then
  echo "ℹ️  Combined Allure job not found on pipeline run $pipeline_id"
  exit 0
fi

echo "   Re-running combined Allure job $job_id"
gh run rerun "$pipeline_id" --job "$job_id"
echo "✅ Combined Allure job re-run requested"
