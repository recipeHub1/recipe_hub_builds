# recipe_hub_builds

Sideload builds of Recipe Hub for SideStore. Add this source in SideStore:

```
https://github.com/recipeHub1/recipe_hub_builds/releases/latest/download/apps.json
```

## Making a build

Actions → **iOS sideload build** → Run workflow, and pick the recipe_hub_app branch to build (default `main`). Each run publishes a `build-N` release with the `.ipa`, `apps.json` and the icon.

The build runs in this repo because it is public: GitHub's macOS runners are free for public repos, while the private app repo pays for every macOS minute.

One-time setup, in this repo's Settings → Secrets and variables → Actions:

- Secret `APP_REPO_TOKEN`: a fine-grained personal access token with resource owner `recipeHub1`, access to `recipe_hub_app` only, and **Contents: Read-only**. The workflow uses it only to check out the app code.
- Variable `API_BASE_URL` (optional): the backend URL baked into the app.

Everything here is public: the workflow file, the build logs and the releases.
