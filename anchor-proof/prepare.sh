#!/usr/bin/env bash
# Run by a maintainer in a clean checkout of the test repository's main.
set -euo pipefail
scenario="${1:?setup, prepare, rebuild, land, publish or cleanup required}"
test "$(git remote get-url origin | sed 's#.*github.com[:/]##; s#\.git$##')" = wyrd-company/intentional-release-test
test "$(git branch --show-current)" = main
test -z "$(git status --porcelain)"
git pull --ff-only origin main

workflow_tree() {
  cat >.github/workflows/anchor-proof-tree.yml <<EOF
name: Anchor proof tree $1
on: workflow_dispatch
permissions: {}
jobs:
  marker:
    runs-on: ubuntu-24.04
    steps:
      - run: echo $1
EOF
  git add -- .github/workflows/anchor-proof-tree.yml
}

case "$scenario" in
  setup)
    test ! -e .intentional
    test -z "$(git ls-remote origin 'refs/tags/anchor-proof/*' 'refs/heads/intentional-release/*')"
    cp -a anchor-proof/fixture/. .
    workflow_tree 0
    git add -- .intentional .github/actions .github/intentional CHANGELOG.md package.json
    git commit -m 'test: seed the release anchor fixture'
    intentional tag --baseline
    git tag anchor-proof/1 HEAD
    intentional add --release-unit app:patch --message 'Prove the direct cut.'
    git add -- .intentional
    git commit -m 'test: record the direct-cut intent'
    git push --atomic origin HEAD:main refs/tags/anchor-proof/1 refs/tags/anchor-proof/1.0.0
    ;;
  prepare)
    workflow_tree 1
    intentional add --release-unit app:patch --message 'Prove the release pull request cut.'
    git add -- .intentional
    git commit -m 'test: record the pull request cut intent'
    git push origin HEAD:main
    ;;
  rebuild)
    workflow_tree 2
    git commit -m 'test: move the workflow tree before rebuilding the candidate'
    git push origin HEAD:main
    ;;
  land)
    git fetch origin refs/heads/intentional-release/next
    git merge --no-ff FETCH_HEAD -m 'test: land the release candidate'
    workflow_tree 3
    git commit -m 'test: move the workflow tree after landing the candidate'
    git push --atomic origin HEAD:main :refs/heads/intentional-release/next
    ;;
  publish)
    workflow_tree 4
    git commit -m 'test: move the workflow tree again before publishing the tag'
    git push origin HEAD:main
    ;;
  cleanup)
    git rm -r -- .intentional .github/actions .github/intentional CHANGELOG.md package.json .github/workflows/anchor-proof-tree.yml
    git commit -m 'test: remove the temporary release anchor fixture'
    git push origin HEAD:main
    while IFS=$'\t' read -r sha ref; do
      if [[ -n "$ref" ]]; then
        git push --force-with-lease="$ref:$sha" origin ":$ref"
      fi
    done < <(git ls-remote --refs origin 'refs/tags/anchor-proof/*' refs/heads/intentional-release/{next,candidate,anchor/anchor-proof/1.0.1,anchor/anchor-proof/1.0.2})
    ;;
  *) exit 2 ;;
esac
