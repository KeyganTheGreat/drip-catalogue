# Drip catalogue

The list of apps in [Drip](https://github.com/KeyganTheGreat/drip), the app store for [Blood](https://github.com/anomalyco/blood) programs. One TOML file per app in [`apps/`](apps).

## How it works

- **`apps/`**: reviewed apps. A change here runs [`build.yml`](.github/workflows/build.yml): every entry is checked against GitHub, every app is built on Linux, macOS and Windows from its exact commit, and a signed app list is published as the latest [release](../../releases/latest). Drip reads `releases/latest/download/index.json`.
- **`discovered/`**: programs the daily [scout](.github/workflows/scout.yml) found on GitHub that nobody has reviewed yet. Drip shows them as "New on GitHub, not reviewed"; they cannot be installed until they are moved into `apps/`. The scout reads [Blood Watch](https://github.com/anomalyco/blood-watch)'s daily snapshot, then one `package.blood` per changed repo to tell programs from libraries.
- **Updates**: when a listed app has a newer commit, the scout applies it if `drip-cat check` passes (licence still permissive, entry valid) and the build server publishes the new build; users with automatic updates get it on their next check. If the check fails, it opens a pull request for a person instead.

## Adding an app

- **Easiest:** open an [Add an app](../../issues/new?template=add-app.yml) issue, or press **Suggest it for Drip** on the app's page in Drip.
- **Or** open a pull request that moves `discovered/apps/<id>.toml` to `apps/<id>.toml` (check the summary and `kind`), or adds a new file. Format and rules: [CONTRIBUTING](https://github.com/KeyganTheGreat/drip/blob/main/CONTRIBUTING.md).

Only permissive licences are listed: MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, ISC, Zlib, Unlicense, 0BSD.

## Reviewing (maintainers)

Before merging an app: it is a real program, the summary is honest, nothing in the code or README is deceptive or harmful, and `kind` is right (`desktop` if it opens a window). The checks and builds run on the pull request's merge; a platform that fails to build is listed as unavailable there.
