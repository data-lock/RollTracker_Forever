# Development workflow

Use short-lived `feature/*` or `fix/*` branches from `develop`. Open pull requests back to `develop`. For a release, open a pull request from `develop` to `main` and merge with a merge commit to preserve shared history.

For urgent fixes, branch from `main`, open a pull request to `main`, then merge the fix back into `develop`. Tag tested releases as `vX.Y.Z`. The tag `upstream-2.21` marks the untouched source import.

The Addon checks job parses Lua 5.1, checks XML structure and verifies manifest paths. Include the client build and [in-game test results](README.md#smoke-test) in release pull requests. Mark untested behavior explicitly.

This checkout is the installed addon. Switching branches changes what WoW loads on the next reload.
