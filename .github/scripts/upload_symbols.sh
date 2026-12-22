#!/usr/bin/env bash
# Gives Sentry what it needs to turn a crash in this build into names and line
# numbers: debug symbols, the names --obfuscate replaced and, on Android, R8's
# mapping. It sends no source code.
#
#   upload_symbols.sh <app folder> <version> <build number>
#
# Reads SENTRY_AUTH_TOKEN (an organization token). The build must have written
# build/symbols and build/obfuscation.map.json. Sentry's own tool does the work;
# nothing from the app repo runs with the token.
set -euo pipefail
APP=$1 VERSION=$2 BUILD=$3
PROJECT=cookit
PLUGIN_VERSION=3.8.0
LOG="${RUNNER_TEMP:-/tmp}/symbols.log"

cd "$APP"
if ! ls build/symbols/*.symbols > /dev/null 2>&1 || [ ! -s build/obfuscation.map.json ]; then
  echo "::error::The build wrote no debug symbols, so its crashes would be unreadable."
  exit 1
fi

# An organization token names its organization.
SENTRY_ORG=$(python3 -I -c '
import base64, json, os
part = os.environ["SENTRY_AUTH_TOKEN"].strip().split("_")[1]
print(json.loads(base64.b64decode(part + "=" * (-len(part) % 4)))["org"])
' 2> /dev/null) || { echo "::error::SENTRY_AUTH_TOKEN isn't a valid organization token."; exit 1; }
export SENTRY_ORG SENTRY_PROJECT="$PROJECT"
# The names the app gives its reports.
export SENTRY_RELEASE="com.anthon.recipehub@$VERSION+$BUILD" SENTRY_DIST="$BUILD"

# The log names files and classes of the app, so it stays on the runner.
if ! {
  dart pub global activate sentry_dart_plugin "$PLUGIN_VERSION" &&
  dart pub global run sentry_dart_plugin \
    --sentry-define=symbols_path=build/symbols \
    --sentry-define=dart_symbol_map_path=build/obfuscation.map.json \
    --sentry-define=commits=false \
    --sentry-define=finalize_release=true
} > "$LOG" 2>&1; then
  grep -oE 'API request failed|\(http status: [0-9]+\)|[Ii]nvalid token|[Pp]roject not found|[Pp]ermission' "$LOG" | sort -u | head -10 || true
  echo "::error::Sentry didn't take the debug symbols. Check that the token is valid and that the project is called \"$PROJECT\"."
  exit 1
fi
echo "Sent the debug symbols of $VERSION ($BUILD) to Sentry."
