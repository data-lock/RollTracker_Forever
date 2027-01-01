# Development workflow

Use short-lived `feature/*` or `fix/*` branches from `develop`. Open pull requests back to `develop`. For a release, open a pull request from `develop` to `main` and merge with a merge commit to preserve shared history.

For urgent fixes, branch from `main`, open a pull request to `main`, then merge the fix back into `develop`. CI tags stable version changes on main as `vX.Y.Z`. The tag `upstream-2.21` marks the untouched source import.

The Addon checks job parses Lua 5.1, checks XML structure and verifies manifest paths. Include the client build and [in-game test results](README.md#smoke-test) in release pull requests. Mark untested behavior explicitly.

This checkout is the installed addon. Switching branches changes what WoW loads on the next reload.

## Local tests

Install [uv](https://docs.astral.sh/uv/) and run both checks from the repository root.

```sh
uv run --with lupa python tests/compile_lua.py
uv run python tests/package_smoke.py
```

The first command compiles TOC Lua files in order and runs every `tests/*_smoke.lua` in a fresh Lua 5.1 runtime with `tests/wow.lua` stubs. The second builds a temporary ZIP and checks its contents and XML. Both run in GitHub Actions. The simulated APIs cannot verify client rendering, combat restrictions or live chat delivery.

To build an installable archive, run `uv run python tools/package_addon.py RollTracker_Forever.zip` with a new output filename.

See the [release guide](RELEASE.md) for automatic builds, tagged versions and automatic publishing.
