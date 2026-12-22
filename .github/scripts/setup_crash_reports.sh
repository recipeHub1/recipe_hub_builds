#!/usr/bin/env bash
# Checks the Sentry settings before a build, and passes the flags for
# `flutter build` on to the later steps as CRASH_REPORT_FLAGS. Without both
# secrets the app is built without crash reports, and the flags are unset.
#
#   SENTRY_DSN=... SENTRY_AUTH_TOKEN=... [CRASH_TEST=true] setup_crash_reports.sh <app folder>
set -euo pipefail
APP=$(cd "$1" && pwd)

fail() { echo "::error::$1"; exit 1; }

if [ -z "${SENTRY_DSN:-}" ] && [ -z "${SENTRY_AUTH_TOKEN:-}" ]; then
  [ "${CRASH_TEST:-}" != true ] || fail "A crash test needs the secrets SENTRY_DSN and SENTRY_AUTH_TOKEN."
  echo "::notice::This build sends no crash reports: SENTRY_DSN and SENTRY_AUTH_TOKEN aren't set."
  exit 0
fi
[ -n "${SENTRY_DSN:-}" ] || fail "The secret SENTRY_DSN is missing."
[ -n "${SENTRY_AUTH_TOKEN:-}" ] || fail "The secret SENTRY_AUTH_TOKEN is missing."

# The privacy policy says that crash reports are stored in the EU.
[[ "$SENTRY_DSN" =~ ^https://[0-9a-f]+@o[0-9]+\.ingest\.de\.sentry\.io/[0-9]+$ ]] ||
  fail "SENTRY_DSN must be the DSN of a Sentry project in the EU: https://...@o....ingest.de.sentry.io/..."
[[ "$SENTRY_AUTH_TOKEN" == sntrys_* ]] ||
  fail "SENTRY_AUTH_TOKEN must be an organization token, which starts with sntrys_"

# --obfuscate hides the names in the code. upload_symbols.sh gives them to Sentry.
FLAGS="--dart-define=SENTRY_DSN=$SENTRY_DSN --obfuscate --split-debug-info=build/symbols"
FLAGS+=" --extra-gen-snapshot-options=--save-obfuscation-map=$APP/build/obfuscation.map.json"
if [ "${CRASH_TEST:-}" = true ]; then FLAGS+=" --dart-define=CRASH_TEST=true"; fi
mkdir -p "$APP/build"
echo "CRASH_REPORT_FLAGS=$FLAGS" >> "$GITHUB_ENV"
echo "This build sends crash reports."
