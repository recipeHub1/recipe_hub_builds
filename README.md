# recipe_hub_builds

Builds the Recipe Hub iOS app, and publishes it for SideStore or uploads it to TestFlight. The app's source is in a private repo.

- **Make a build:** Actions → **iOS sideload build** → *Run workflow*, and give the app branch to build.
- **SideStore source:** `https://github.com/recipeHub1/recipe_hub_builds/releases/latest/download/apps.json`
- **TestFlight build:** Actions → **iOS TestFlight build** → *Run workflow*. It uses the test backend and is for internal testers only. The secrets it needs are listed at the top of [`ios-testflight.yml`](.github/workflows/ios-testflight.yml).

This repo and its Actions logs are public. Never commit source, keys or tokens here, or print them in a workflow.
