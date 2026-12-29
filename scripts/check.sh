#!/usr/bin/env bash
# The one command that verifies this repository. Run it before every commit; CI runs the same script.
# A step that cannot run yet stays in and prints "N/A" with a one-line reason.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n== %s\n' "$1"; }

step "Lint"
# Shell scripts are checked for syntax; the stack's linter and formatter check the rest.
for script in scripts/*.sh; do
  bash -n "$script"
  echo "syntax ok: $script"
done
if command -v swiftlint >/dev/null 2>&1; then swiftlint --strict; else echo "N/A: swiftlint is not installed."; fi

step "Test"
xcodebuild test -project Outputs.xcodeproj -scheme "${SCHEME:-Outputs}" -destination "${DESTINATION:-platform=macOS}" \
  -skipPackagePluginValidation CODE_SIGNING_ALLOWED=NO

step "Build"
echo "N/A: xcodebuild test above builds the scheme."
