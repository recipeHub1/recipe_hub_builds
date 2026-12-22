# recipe_hub_builds

Builds the Cookit app: for iOS through SideStore or TestFlight, and for Android through Google Play. The app's source is in a private repo.

- **Make a build:** Actions → **iOS sideload build** → *Run workflow*, and give the app branch to build.
- **SideStore source:** `https://github.com/recipeHub1/recipe_hub_builds/releases/latest/download/apps.json`
- **TestFlight build:** Actions → **iOS TestFlight build** → *Run workflow*. Choose the backend: builds for `test` only reach internal testers, builds for `production` can also go to external testers and the App Store. The secrets it needs are listed at the top of [`ios-testflight.yml`](.github/workflows/ios-testflight.yml).
- **Android build:** Actions → **Android Play build** → *Run workflow*. It saves a signed `.aab` as a draft release, which you upload in the Play Console. Choose the backend: upload builds for `test` to Internal testing only. Never publish the draft. The secrets it needs are listed at the top of [`android-play.yml`](.github/workflows/android-play.yml).

This repo and its Actions logs are public. Never commit source, keys or tokens here, or print them in a workflow.
