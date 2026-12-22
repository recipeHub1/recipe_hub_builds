#!/usr/bin/env bash
# Checks the backend address a store build gets. Never prints it: the logs are
# public.
#
# Usage: API_BASE_URL=https://... check_backend.sh
set -euo pipefail

NAME=TESTFLIGHT_API_BASE_URL
URL="${API_BASE_URL:-}"
fail() { echo "::error::$1"; exit 1; }

[ -n "$URL" ] || fail "The secret $NAME is missing."
# Only https, a host name with a dot, and nothing after it but a slash.
[[ "$URL" =~ ^https://[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+/?$ ]] ||
  fail "$NAME must be an https address without a path, such as https://api.example.com"
[[ ! "$URL" =~ ^https://[0-9.]+/?$ ]] || fail "$NAME must be a host name, not an IP address."

# The stores need the privacy policy, so the production backend must serve it.
STATUS=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 --retry 3 \
  --retry-all-errors "${URL%/}/privacy" 2>/dev/null) || STATUS=000
case "$STATUS" in
  200) echo "The backend answers." ;;
  403) echo "::warning::The backend refused the check from GitHub (403). Open its /privacy page yourself to make sure it is up." ;;
  000) fail "The backend doesn't answer." ;;
  404) fail "The backend has no privacy policy page. Set the LEGAL_ settings on that server." ;;
  *) fail "The backend's privacy policy page answers $STATUS." ;;
esac
