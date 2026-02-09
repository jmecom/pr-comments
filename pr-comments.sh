#!/usr/bin/env bash
set -euo pipefail

if [[ $# -eq 0 ]]; then
  pr="$(gh pr view --json number -q .number)"
  repo="$(gh repo view --json nameWithOwner -q .nameWithOwner)"
elif [[ "$1" =~ github\.com/([^/]+/[^/]+)/pull/([0-9]+) ]]; then
  repo="${BASH_REMATCH[1]}"
  pr="${BASH_REMATCH[2]}"
else
  pr="$1"
  repo="${2:-$(gh repo view --json nameWithOwner -q .nameWithOwner)}"
fi

gh api --paginate "repos/${repo}/pulls/${pr}/comments" \
  --jq '[.[] | {user: .user.login, path: .path, line: (.line // .original_line), diff_hunk: .diff_hunk, body: .body, in_reply_to_id: .in_reply_to_id, created_at: .created_at}]' \
  | jq -s 'add'
