#!/bin/sh
# Run the comparisons: scripts/check.sh libreOffice poi edits
# docs/checks.md says what each of them compares, and how to get its data.
# It runs all of them, and fails when one is not as expected.
set -eu
cd "$(dirname "$0")/.."

status=0
for name in "$@"; do
    echo "## $name"
    scripts/pharo.sh "SFChecks run: #$name" || status=1
    if [ -n "${GITHUB_STEP_SUMMARY:-}" ] && [ -f "data/reports/$name.md" ]; then
        { echo "## $name"; echo; cat "data/reports/$name.md"; echo; } >>"$GITHUB_STEP_SUMMARY"
    fi
done
exit $status
