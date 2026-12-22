"""Checks, before the long build, that App Store Connect accepts the API key and
has the app. Without the app, Xcode only says "Error Downloading App Information".

Reads ASC_KEY_P8, ASC_KEY_ID, ASC_ISSUER_ID and BUNDLE_ID from the environment.
The logs are public: print nothing from the key or the token.
"""

import base64
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

API = os.environ.get("ASC_API", "https://api.appstoreconnect.apple.com")


def fail(message):
    print(f"::error::{message}")
    sys.exit(1)


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def raw_signature(der):
    """The two 32-byte numbers a token needs, from openssl's DER signature."""

    def number(at):
        size = der[at + 1]
        return der[at + 2 : at + 2 + size].lstrip(b"\0").rjust(32, b"\0"), at + 2 + size

    r, at = number(2)
    s, _ = number(at)
    return r + s


def token(key, key_id, issuer):
    now = int(time.time())
    head = {"alg": "ES256", "kid": key_id, "typ": "JWT"}
    body = {"iss": issuer, "iat": now, "exp": now + 600, "aud": "appstoreconnect-v1"}
    text = ".".join(b64(json.dumps(part).encode()) for part in (head, body))
    with tempfile.NamedTemporaryFile("w", suffix=".p8") as file:  # only we can read it
        file.write(key.strip() + "\n")
        file.flush()
        signed = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", file.name],
            input=text.encode(),
            capture_output=True,
        )
    if signed.returncode:
        fail("ASC_KEY_P8 can't be read as a key. Paste the whole .p8 file again.")
    return f"{text}.{b64(raw_signature(signed.stdout))}"


def main():
    env = {k: os.environ[k].strip() for k in ("ASC_KEY_P8", "ASC_KEY_ID", "ASC_ISSUER_ID", "BUNDLE_ID")}
    bundle = env["BUNDLE_ID"]
    query = urllib.parse.urlencode({"filter[bundleId]": bundle, "fields[apps]": "bundleId"})
    request = urllib.request.Request(
        f"{API}/v1/apps?{query}",
        headers={"Authorization": "Bearer " + token(env["ASC_KEY_P8"], env["ASC_KEY_ID"], env["ASC_ISSUER_ID"])},
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            apps = json.load(response)["data"]
    except urllib.error.HTTPError as error:
        if error.code == 401:
            fail(
                "App Store Connect refused the API key. Check that ASC_KEY_ID, ASC_ISSUER_ID and "
                "ASC_KEY_P8 belong to the same team key, and that it isn't revoked."
            )
        if error.code == 403:
            fail(
                "App Store Connect knows the API key but doesn't allow this. Accept any waiting "
                "agreement under Business, and give the key the Admin role."
            )
        fail(f"App Store Connect answered with HTTP {error.code}. Try again later.")
    except urllib.error.URLError:
        fail("Couldn't reach App Store Connect. Try again later.")
    # The filter can also match longer bundle IDs.
    if not any(app["attributes"]["bundleId"] == bundle for app in apps):
        fail(
            f"App Store Connect has no app with the bundle ID {bundle}. Create it under Apps, + , "
            "New App, then run this again."
        )
    print(f"App Store Connect accepts the key and has {bundle}.")


if __name__ == "__main__":
    main()
