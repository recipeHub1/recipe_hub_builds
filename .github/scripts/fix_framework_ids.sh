#!/usr/bin/env bash
# Gives the frameworks in an unsigned archive their own names before Xcode
# signs them.
#
# Xcode 26 puts an empty stand-in in the app for a framework that is linked
# statically, such as Sentry. The linker signs it under the name "arm64-apple"
# instead of the framework's bundle ID. The export keeps that name when it signs
# again, and App Store Connect then refuses the app: "Sentry.framework/Sentry is
# not properly signed".
#
#   fix_framework_ids.sh <Runner.xcarchive>
set -euo pipefail

fail() { echo "::error::$1"; exit 1; }
name_in_signature() { codesign -dv "$1" 2>&1 | sed -n 's/^Identifier=//p'; }

APP="$1/Products/Applications/Runner.app"
[ -d "$APP" ] || fail "There is no app in the archive."

for framework in "$APP"/Frameworks/*.framework; do
  [ -d "$framework" ] || continue
  name=$(basename "$framework")
  want=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$framework/Info.plist")
  have=$(name_in_signature "$framework" || true)
  # One without a signature gets the right name when it is exported.
  if [ -z "$have" ] || [ "$have" = "$want" ]; then
    echo "$name: OK"
    continue
  fi
  codesign --force --sign - --identifier "$want" "$framework" 2>/dev/null ||
    fail "$name couldn't be signed again."
  [ "$(name_in_signature "$framework")" = "$want" ] || fail "$name still has the wrong name."
  echo "$name: was signed as $have, now as $want"
done
