# intentional-release-test

A repository to test Intentional Release.

## The checkpoint's demo release

The repository root holds a small release unit, `demo`, that Intentional Release's checkpoint releases end to end through the chain the [release chain template](https://github.com/wyrd-company/intentional-release/tree/epic/tracked-intentional/templates/release-chain) writes. `.toha.json` records the template commit and the answers.

| Path | What it is |
| --- | --- |
| `package.json`, `.intentional/` | The `demo` release unit. Its tags are its bare versions, such as `0.1.0`, so its floating Action tag is `0`. |
| `bin/demo` | The program each release builds. The build writes the version into it. |
| `action.yml` | The Action at the root, released through its floating major tag. |
| `.github/actions/build-release`, `smoke-release`, `announce-release` | The repository's own build, smoke test and announcement actions that the chain runs. |
| `.github/workflows/ci.yml` | CI. A successful run for a push to `main` starts `version.yml`. |
| `.github/workflows/docs.yml` | The release hook `docs`. It writes to its job summary and publishes nothing. |

The chain publishes only inside this repository: GitHub Releases, version tags, the floating tag `0` and branches under `intentional-release/`.

### Planted faults

The checkpoint makes steps fail on purpose. While the branch `test-fault/smoke-<version>` exists, the smoke action fails in the first attempt of a run for that version. While `test-fault/hook-<tag>` exists, the docs hook fails in the first attempt of a run for that tag. A re-run, which is a later attempt, passes. Create a fault branch at any commit before the release is cut, and delete it afterwards.

To release `demo`, add an intent, such as `intentional add --release-unit demo:minor --message "Say hello."`, and push it to `main`.

The `anchor-proof/` harness from an earlier test needs a root without `.intentional`. Remove the demo release unit before you run it again.
