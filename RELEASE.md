# Release guide

[Run Build and release addon](https://github.com/data-lock/RollTracker_Forever/actions/workflows/checks.yml) from the Actions tab. Builds never need a personal GitHub token. The repository is public, so treat source, tags, build artifacts and logs as public.

## Build and test

- Pull requests to `develop` or `main` run **Addon checks**. Merge feature branches into `develop`.
- Pushes to either branch build an artifact after testing. Download it from the workflow run within 30 days. Open the artifact wrapper to find the installable ZIP, SHA256SUMS and notes.md. Extract only the inner ZIP under Interface/AddOns.
- For a local-only ZIP, use the [local packaging command](CONTRIBUTING.md#local-tests). No GitHub upload is needed.

## Prepare a stable version

1. On a branch from `develop`, set the TOC version to X.Y.Z, update README.md and add `releases/vX.Y.Z.md` with player-facing changes. Include in-game test results in the PR. Merge to `develop`, then merge a release PR into `main`.
2. From a clean checkout, fetch the remote and tag the tested main commit. Replace vX.Y.Z with the actual version. The TOC omits the v.

   ```sh
   git fetch origin
   git tag -a vX.Y.Z origin/main -m "RollTracker Forever vX.Y.Z"
   git push origin vX.Y.Z
   ```

3. The tag starts a build only. A release tag must match the TOC and point to a commit on main. Never move a published tag. Fix problems with a new version.
4. To rebuild an existing tag, choose **Run workflow**, select **main**, choose **build** and enter the tag. A blank tag builds the selected branch. Tagged runs use the tests, package script and optional notes from the tagged commit. Older tags without notes use a source link.

## Optional distribution

Select **main** and the stable tag for each of these separate manual runs. Both rerun checks before preparing a file. Neither destination requires the other.

- **github-draft** uses GitHub's built-in token. Review the unpublished draft under [Releases](https://github.com/data-lock/RollTracker_Forever/releases) before publishing it yourself. Existing drafts and releases are never replaced.
- **curseforge-stage** uploads the file for review with manual release requested. Check the author dashboard for the file before retrying an interrupted upload. Release the file there when ready. This does not edit the project description.

## One-time CurseForge setup

Confirm the project belongs to you and its name is available. The [existing RollTracker Forever listing](https://www.curseforge.com/wow/addons/rolltracker-forever) may be a different author's project. Use the ID from your own author dashboard. Do not reuse the original addon or Warlock HUD project ID.

In [Settings → Environments](https://github.com/data-lock/RollTracker_Forever/settings/environments), select **curseforge**, which allows deployments only from main. Set these values there.

| Kind | Name | Value |
| --- | --- | --- |
| Environment variable | CF_PROJECT_ID | Numeric ID of your own RollTracker project |
| Environment secret | CF_API_TOKEN | CurseForge author upload token for an account authorized for the project |
| Optional environment variable | CF_GAME_VERSION | CurseForge game version name. Defaults to 1.60.1 |

Use the [CurseForge Upload API instructions](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api) to generate an author token. Keep it out of git, logs, screenshots and chat. If the project needs an initial file, use the tested inner ZIP in the [submission process](https://support.curseforge.com/support/solutions/articles/9000197241-creating-and-submitting-a-project). Avoid uploading the same file twice.
