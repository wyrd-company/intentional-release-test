#!/usr/bin/env bash
set -euo pipefail
export SCENARIO="${1:?scenario required}"
test "$GITHUB_REPOSITORY" = wyrd-company/intentional-release-test
export PROOF_GIT
PROOF_GIT="$(command -v git)"
mkdir "$RUNNER_TEMP/proof"
ln -s "$PWD/anchor-proof/git" "$RUNNER_TEMP/proof/git"
export PATH="$RUNNER_TEMP/proof:$PATH"
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'

cut=.github/actions/intentional-release/cut/cut.sh
publish=anchor-proof/publish.sh
sha256sum "$cut" "$publish"
remote_ref() {
  git ls-remote origin "$1" | awk -v ref="$1" '$2 == ref { print $1 }'
}
next=refs/heads/intentional-release/next
marker=refs/heads/intentional-release/candidate
old_anchor=refs/heads/intentional-release/anchor/anchor-proof/1.0.1
anchor=refs/heads/intentional-release/anchor/anchor-proof/1.0.2
case "$SCENARIO" in
  direct)
    bash "$cut" direct main "$RUNNER_TEMP/cut"
    version="$(remote_ref 'refs/tags/anchor-proof/1.0.1^{}')"
    test -n "$version"
    test "$version" = "$(remote_ref refs/heads/main)"
    test "$version" = "$(remote_ref "$old_anchor")"
    ;;
  prepare|rebuild)
    bash "$cut" pull-request main "$RUNNER_TEMP/cut"
    candidate="$(remote_ref "$next")"
    test -n "$candidate"
    test "$candidate" = "$(remote_ref "$marker")"
    ;;
  tag)
    bash "$cut" pull-request main "$RUNNER_TEMP/cut"
    version="$(remote_ref 'refs/tags/anchor-proof/1.0.2^{}')"
    test -n "$version"
    test "$version" = "$(remote_ref "$anchor")"
    test -z "$(remote_ref "$marker")"
    ;;
  publish)
    export RELEASE=anchor-proof/1.0.2 COMMIT UNITS
    description="$RUNNER_TEMP/description"
    GITHUB_OUTPUT="$description" bash .github/actions/intentional-release/describe/describe.sh "$RELEASE" "$RUNNER_TEMP/describe"
    COMMIT="$(awk '/^commit<</ { getline; print }' "$description")"
    UNITS="$(awk '/^units<</ { getline; print }' "$description")"
    test "$COMMIT" = "$(git rev-parse HEAD)"
    bash -e "$publish"
    test "$COMMIT" = "$(remote_ref refs/tags/anchor-proof/1)"
    test -z "$(remote_ref "$anchor")"
    test -z "$(remote_ref "$old_anchor")"
    ;;
  *) exit 2 ;;
esac
echo "Verified all remote refs for $SCENARIO."
