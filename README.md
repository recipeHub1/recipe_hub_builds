# recipe_hub_builds

Builds the Cookit app: for iOS through SideStore or TestFlight, and for Android through Google Play. The app's source is in a private repo.

- **Make a build:** Actions → **iOS sideload build** → *Run workflow*, and give the app branch to build.
- **SideStore source:** `https://github.com/recipeHub1/recipe_hub_builds/releases/latest/download/apps.json`
- **TestFlight build:** Actions → **iOS TestFlight build** → *Run workflow*. It uses the production backend, and you choose who gets it in App Store Connect. The secrets it needs are listed at the top of [`ios-testflight.yml`](.github/workflows/ios-testflight.yml).
- **Android build:** Actions → **Android Play build** → *Run workflow*. It saves a signed `.aab` as a draft release, which you upload in the Play Console. It uses the production backend. Never publish the draft. The secrets it needs are listed at the top of [`android-play.yml`](.github/workflows/android-play.yml).

## Crash reports

All three builds can send crashes and errors to [Sentry](https://sentry.io), with its data in the EU. It is off until the secrets are set.

1. Make a Sentry organization. Choose **European Union (EU)** as the data storage location: it can't be changed later.
2. In the organization's or the project's *Settings → Security & Privacy*, turn on the setting that stops Sentry from storing IP addresses. Under *Advanced Data Scrubbing* add a rule: **Remove**, **Anything**, from `$user.geo.**`. The app's privacy policy promises both.
3. Make a project for **Flutter** and call it `cookit`.
4. Add two secrets here, under *Settings → Secrets and variables → Actions*:
   - `SENTRY_DSN`: from the project's *Settings → Client Keys (DSN)*
   - `SENTRY_AUTH_TOKEN`: from the organization's *Settings → Organization Tokens*. It can only upload builds.
5. Set `LEGAL_CRASH_REPORTS=true` and a new `LEGAL_DATE` on the backend, so that the privacy policy mentions the reports, before the build goes out.

To test it, tick **crash_test** when you run a build. The app then throws one error 5 seconds after it starts, and goes on. It should show up in Sentry as `TestCrash`, pointing at `crash_reporting.dart`.

This repo and its Actions logs are public. Never commit source, keys or tokens here, or print them in a workflow.
