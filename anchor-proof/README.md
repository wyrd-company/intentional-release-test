# Release anchor proof

Run this from a clean checkout of `main` on the dedicated test repository with Intentional 0.5.1 on PATH. The fixture is a snapshot of the rendered cut and its helpers from Intentional Release at `d9f5e33`. `publish.sh` is the Git push step from that revision's rendered major-tag workflow. The recorded runs used the same cut and publisher bytes and an earlier formatting of `older-anchors.mjs` with different line wrapping and trailing commas. The fixture now matches the reviewed revision's formatting. The formatting sync did not require repeating the hosted runs.

| Maintainer command | Dispatch scenario | What the run verifies |
| --- | --- | --- |
| `bash anchor-proof/prepare.sh setup` | `direct` | The default branch tip permits the atomic version commit, version tag and anchor push. |
| `bash anchor-proof/prepare.sh prepare` | `prepare` | The pull request branch and candidate marker are created together. |
| `bash anchor-proof/prepare.sh rebuild` | `rebuild` | Both branches move together after a workflow change, with the old marker at a different workflow tree. |
| `bash anchor-proof/prepare.sh land` | `tag` | Only the marker has the landed commit's workflow files. The atomic tag and anchor push succeeds, then the marker is deleted. |
| `bash anchor-proof/prepare.sh publish` | `publish` | Only the anchor has the release commit's workflow files. The existing major tag has a different tree. The major tag moves, then both the release's anchor and the older release's anchor are deleted. |

Run each row in order. Dispatch with `gh workflow run anchor-proof.yml -R wyrd-company/intentional-release-test -f scenario=NAME` and check that the named run succeeds before continuing. The job uses its own `GITHUB_TOKEN` with `contents: write`. Its Git wrapper verifies the refs and trees immediately before forwarding each push. The job reads the refs back after doing the work.

After the runs, use `bash anchor-proof/prepare.sh cleanup` to remove the temporary root fixture, branches and tags. The harness and the Actions runs stay available for a repeat.
