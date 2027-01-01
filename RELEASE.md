# Release guide

[Run Build and release addon](https://github.com/data-lock/RollTracker_Forever/actions/workflows/checks.yml) from the Actions tab. Builds never need a personal GitHub token. The repository is public, so treat source, tags, build artifacts and logs as public.

## Build and test

- Pull requests to `develop` or `main` run **Addon checks**. Merge feature branches into `develop`.
- Pushes to either branch build an artifact after testing. Download it from the workflow run within 30 days. Open the artifact wrapper to find the installable ZIP, SHA256SUMS and notes.md. Extract only the inner ZIP under Interface/AddOns.
- For a local-only ZIP, use the [local packaging command](CONTRIBUTING.md#local-tests). No GitHub upload is needed.

## Prepare a stable version

1. On a branch from `develop`, set the TOC version to X.Y.Z, update README.md and add `releases/vX.Y.Z.md` with player-facing changes. Include in-game test results in the PR. Merge to `develop`, then merge a release PR into `main`.
2. A stable TOC version change on main requires a fresh tag name and release notes. After checks pass, Actions creates the tag and public GitHub release with the ZIP and SHA256SUMS. The same ZIP goes to [CurseForge project 1913705](https://www.curseforge.com/wow/addons/rolltracker-forever-rtf) for automatic publication after review.
3. Development versions such as 0.3.1-dev.1, unchanged versions and tag pushes only build. Never move a published tag.
4. If submission fails, check the CurseForge dashboard for the file before rerunning failed jobs only. A full rerun will reject the existing tag.

## Manual runs

Choose main and an existing stable tag. Use **build** to rebuild without publishing. For manual distribution, select one of these options.

- **github-draft** uses GitHub's built-in token. Review the unpublished draft under [Releases](https://github.com/data-lock/RollTracker_Forever/releases) before publishing it yourself. Existing drafts and releases are never replaced.
- **curseforge-stage** uploads the file for review with manual release requested. Check the author dashboard for the file before retrying an interrupted upload. Release the file there when ready. This does not edit the project description.

## One-time CurseForge setup

In [Settings → Environments](https://github.com/data-lock/RollTracker_Forever/settings/environments), select **curseforge**, which allows deployments only from main. Set these values there.

| Kind | Name | Value |
| --- | --- | --- |
| Environment variable | CF_PROJECT_ID | 1913705 |
| Environment secret | CF_API_TOKEN | CurseForge author upload token for an account authorized for the project |
| Optional environment variable | CF_GAME_VERSION | CurseForge game version name. Defaults to 1.60.1 |

Use the [CurseForge Upload API instructions](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api) to generate an author token. Keep it out of git, logs, screenshots and chat. If the project needs an initial file, use the tested inner ZIP in the [submission process](https://support.curseforge.com/support/solutions/articles/9000197241-creating-and-submitting-a-project). Avoid uploading the same file twice.
