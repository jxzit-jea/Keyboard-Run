#!/bin/sh
# Flags a push to main or develop that did not come from a merged pull request, and any forced push.
# DETECTION, not prevention: GitHub Free cannot block pushes on a private personal repository (docs/Decisions.md D-013).
# Env: GH_TOKEN, REPO (owner/name), BRANCH, SHA, FORCED (true/false), ACTOR. DRY_RUN=1 prints instead of opening an issue.
set -eu

prs=0
for attempt in 1 2 3 4 5 6; do  # the merge commit -> pull request link can appear a few seconds after the push
  prs=$(gh api "repos/$REPO/commits/$SHA/pulls" --jq '[.[] | select(.merged_at != null and .base.ref == env.BRANCH)] | length')
  [ "$prs" -gt 0 ] && break
  [ "$attempt" -lt 6 ] && sleep "${RETRY_SECONDS:-10}"
done

reason=""
[ "$FORCED" = "true" ] && reason="forced push (history on $BRANCH was rewritten)"
[ "$prs" -eq 0 ] && reason="${reason:+$reason; }direct push: $SHA is not the result of a merged pull request into $BRANCH"

if [ -z "$reason" ]; then
  echo "OK: $SHA on $BRANCH came from a merged pull request."
  exit 0
fi

title="[GUARD] Unreviewed change on $BRANCH by $ACTOR"
body="The push-guard workflow detected: $reason.

- Branch: \`$BRANCH\`
- Commit: https://github.com/$REPO/commit/$SHA
- Pushed by: $ACTOR

GitHub Free cannot block this on a private repository, so it is reported instead (D-013).
What to do: the project owner reviews the commit. If it must be undone, revert it through a pull request.
Never fix it with another force-push."

if [ "${DRY_RUN:-}" = "1" ]; then
  echo "DRY RUN, would open issue: $title"
  echo "$reason"
else
  gh issue create --repo "$REPO" --title "$title" --label blocker --body "$body"
fi
echo "::error::$reason"
exit 1
