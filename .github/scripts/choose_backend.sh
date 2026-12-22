#!/usr/bin/env bash
# Picks the backend a store build talks to, checks it, and passes its address to
# the later steps as API_BASE_URL. Never prints the address: the logs are public.
#
# Usage: BACKEND=test|production TEST_URL=... PRODUCTION_URL=... choose_backend.sh
#
# A production build stops here when the production address is missing, so it can
# never fall back to the test backend.
set -euo pipefail

fail() { echo "::error::$1"; exit 1; }

case "${BACKEND:-}" in
  test) NAME=TESTFLIGHT_API_BASE_URL; URL="${TEST_URL:-}" ;;
  production) NAME=PRODUCTION_API_BASE_URL; URL="${PRODUCTION_URL:-}" ;;
  *) fail "The backend must be test or production." ;;
esac

[ -n "$URL" ] || fail "The secret $NAME is missing."
URL="${URL//[[:space:]]/}"
URL="${URL%/}"
# GitHub hides a secret only when it is printed exactly as saved, so hide the
# trimmed address too.
echo "::add-mask::$URL"
[[ "$URL" == https://* ]] || fail "$NAME must start with https://"

if [ "$BACKEND" = production ]; then
  # Only a host name with a dot, and nothing after it.
  [[ "$URL" =~ ^https://[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ]] ||
    fail "$NAME must be an address without a path, such as https://api.example.com"
  [[ ! "$URL" =~ ^https://[0-9.]+$ ]] || fail "$NAME must be a host name, not an IP address."
  TEST="${TEST_URL:-}"
  TEST="${TEST//[[:space:]]/}"
  TEST="${TEST%/}"
  [ "${URL,,}" != "${TEST,,}" ] || fail "$NAME is the same address as the test backend."

  # The stores need the privacy policy, so a production backend must serve it.
  STATUS=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 --retry 3 \
    --retry-all-errors "$URL/privacy" 2>/dev/null) || STATUS=000
  case "$STATUS" in
    200) ;;
    403) echo "::warning::The production backend refused the check from GitHub (403). Open its /privacy page yourself to make sure it is up." ;;
    000) fail "The production backend doesn't answer." ;;
    404) fail "The production backend has no privacy policy page. Set the LEGAL_ settings on that server." ;;
    *) fail "The production backend's privacy policy page answers $STATUS." ;;
  esac
fi

echo "API_BASE_URL=$URL" >> "$GITHUB_ENV"
echo "This build uses the $BACKEND backend."
