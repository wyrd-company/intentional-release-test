# intentional-release-test

A repository to test Intentional Release.

## The demo releases

The repository holds three small release units that the [release chain template](https://github.com/wyrd-company/intentional-release/tree/main/templates/release-chain) releases end to end. `.toha.json` records the template commit and the answers in use.

| Release unit | What it is |
| --- | --- |
| `demo` | The program in `bin/demo`, the Action in `action.yml`, and the Python package in `python/` (`wyrd-intentional-release-test`). Its tags are bare versions, such as `0.1.0`. |
| `demo-docs` | `docs/`, released through the hook `docs.yml`, which writes to its job summary and publishes nothing. |
| `image` | `image/`, a container image on `ghcr.io/wyrd-company/intentional-release-test/issue-188`. |

The actions in `.github/actions/` whose names start with `build-`, `smoke-` or `announce-` are the repository's own. The chain publishes only inside this repository and its container package.

To release a unit, add an intent, such as `intentional add --release-unit demo:minor --message "Say hello."`, and push it to `main`.

### Planted faults

While the branch `test-fault/hook-<tag>` exists, the hook fails on the first attempt of the run at that tag. While `test-fault/smoke-<version>` exists, the smoke test of `demo` does the same. Re-run the failed jobs to continue the release.

While `test-fault/announce-<tag>` exists, the announcement fails the same way. While `test-early/<tag>` exists, the hook publishes the draft GitHub Release itself.
