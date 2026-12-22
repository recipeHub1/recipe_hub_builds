#!/usr/bin/env bash
# Replaces the debug signature on an Android app bundle with the upload key's.
#
#   sign_bundle.sh <in.aab> <out.aab> <keystore>
#
# Reads the keystore password from KEYSTORE_PASSWORD. The key's alias is "upload".
set -euo pipefail
IN=$1 OUT=$2 KEYSTORE=$3
ALIAS=upload

if ! keytool -list -keystore "$KEYSTORE" -storepass:env KEYSTORE_PASSWORD -alias "$ALIAS" > /dev/null 2>&1; then
  echo "::error::Can't open the key. Check ANDROID_KEYSTORE_BASE64 and ANDROID_KEYSTORE_PASSWORD, and that the key's alias is \"$ALIAS\"."
  exit 1
fi

cp "$IN" "$OUT"
# zip exits with 12 when there is no old signature to remove.
zip -q -d "$OUT" 'META-INF/MANIFEST.MF' 'META-INF/*.SF' 'META-INF/*.RSA' 'META-INF/*.DSA' 'META-INF/*.EC' > /dev/null || [ $? -eq 12 ]

jarsigner -keystore "$KEYSTORE" -storepass:env KEYSTORE_PASSWORD \
  -sigalg SHA256withRSA -digestalg SHA-256 "$OUT" "$ALIAS" > /dev/null

fingerprint() { grep -m1 -oE 'SHA256: [0-9A-F:]+'; }
WANT=$(keytool -list -v -keystore "$KEYSTORE" -storepass:env KEYSTORE_PASSWORD -alias "$ALIAS" 2> /dev/null | fingerprint)
GOT=$(keytool -printcert -jarfile "$OUT" 2> /dev/null | fingerprint)
if [ -z "$WANT" ] || [ "$WANT" != "$GOT" ] || ! jarsigner -verify "$OUT" > /dev/null; then
  echo "::error::The bundle isn't signed with the upload key."
  exit 1
fi
echo "Signed with the upload key."
