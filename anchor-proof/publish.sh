# shellcheck source=/dev/null
source .github/actions/intentional-release/branch-refs.sh
plan=.github/intentional/plan.json
refs="$(jq -L .github/actions/intentional-release -er --argjson units "$UNITS" '
  include "release-targets";
  release_targets($units)["github-action-major-tag"] as $target
  | if $target == null then error("this release has no Action major tag")
    else ($units[] | select(.id == $target.release_unit)) as $unit
      | [$target.consumer_path.tag, $unit.tag, $unit.id, $unit.version] | @tsv
    end
' "$plan")"
IFS=$'\t' read -r major_tag unit_tag action_unit version <<<"$refs"
if [[ "$(git rev-parse --verify "refs/tags/$unit_tag^{commit}")" != "$COMMIT" ]]; then
  echo "::error::Action unit tag $unit_tag does not point to the release commit $COMMIT."
  exit 1
fi

# Send the token to the repository server only on the remote Git calls.
auth="$(printf 'x-access-token:%s' "$GH_TOKEN" | base64 -w0)"
echo "::add-mask::$auth"
git_remote() {
  GIT_CONFIG_COUNT=1 \
  GIT_CONFIG_KEY_0="http.$GITHUB_SERVER_URL/.extraheader" \
  GIT_CONFIG_VALUE_0="AUTHORIZATION: basic $auth" \
    git "$@"
}

ref="refs/tags/$major_tag"
anchor_prefix="$(anchor_branch_prefix)"
own_anchor="$anchor_prefix$RELEASE"
existing="$(git_remote ls-remote origin "$ref" "$ref^{}")"
current="$(awk -v ref="$ref" '$2 == ref { print $1 }' <<<"$existing")"
peeled="$(awk -v ref="$ref^{}" '$2 == ref { print $1 }' <<<"$existing")"
if [[ "${peeled:-$current}" == "$COMMIT" ]]; then
  echo "The Action major tag $major_tag already points to $COMMIT."
else
  options=()
  if [[ -n "$current" ]]; then
    options+=(--force-with-lease="$ref:$current")
  fi
  if output="$(git_remote push "${options[@]}" origin "$COMMIT:$ref" 2>&1)"; then
    printf '%s\n' "$output" >&2
  else
    printf '%s\n' "$output" >&2
    if workflow_permission_refused "$output"; then
      anchor_at="$(remote_oid git_remote "$own_anchor")" || anchor_at=unknown
      release_notice error "GitHub refused to push $major_tag to release commit $COMMIT because its workflow files differ from every branch tip and GITHUB_TOKEN cannot carry the workflows permission. ${own_anchor#refs/heads/} is ${anchor_at:-missing}. Point that branch at the release's version tag $RELEASE, or move $major_tag to $COMMIT by hand, then press Retry."
    else
      release_notice error "Could not push the Action major tag $major_tag. See the Git error above."
    fi
    exit 1
  fi
fi
if uses_workflow_token "$plan"; then
  if anchors="$(git_remote ls-remote origin "$anchor_prefix*")" &&
    obsolete="$(node .github/actions/intentional-release/publish/older-anchors.mjs "$action_unit" "$version" "$anchor_prefix" "$own_anchor" <<<"$anchors")"; then
    while IFS=$'\t' read -r sha branch; do
      if [[ -n "$branch" ]]; then
        delete_release_branch git_remote "$branch" "$sha" "The next successful major-tag publish can retry the deletion."
      fi
    done <<<"$obsolete"
  else
    release_notice warning "Could not read the anchor branches. The next successful major-tag publish can retry the cleanup."
  fi
fi
