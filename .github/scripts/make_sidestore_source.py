"""Write a SideStore/AltStore source (apps.json) describing one IPA build.

Reads its inputs from environment variables so the CI step stays readable:
  IPA_PATH, BUILDS_REPO (owner/name), TAG, VERSION, BUILD_NUMBER
Prints the JSON to stdout.
"""

import datetime
import json
import os

ipa_path = os.environ["IPA_PATH"]
repo = os.environ["BUILDS_REPO"]
tag = os.environ["TAG"]
releases = f"https://github.com/{repo}/releases"

source = {
    "name": "Recipe Hub builds",
    "identifier": "com.anthon.recipehub.source",
    "apps": [
        {
            "name": "Recipe Hub",
            "bundleIdentifier": "com.anthon.recipehub",
            "developerName": "Recipe Hub",
            "localizedDescription": "Development builds of Recipe Hub.",
            "iconURL": f"{releases}/download/{tag}/icon.png",
            "versions": [
                {
                    "version": os.environ["VERSION"],
                    "buildVersion": os.environ["BUILD_NUMBER"],
                    "date": datetime.datetime.now(datetime.timezone.utc)
                    .replace(microsecond=0)
                    .isoformat()
                    .replace("+00:00", "Z"),
                    "localizedDescription": f"Build {os.environ['BUILD_NUMBER']}",
                    "downloadURL": f"{releases}/download/{tag}/RecipeHub.ipa",
                    "size": os.path.getsize(ipa_path),
                    "minOSVersion": "13.0",
                }
            ],
        }
    ],
    "news": [],
}

print(json.dumps(source, indent=2))
