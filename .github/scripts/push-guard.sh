#!/bin/sh
# Flags violations of the single-branch workflow: a forced push to main, or a push to any branch other than main.
# DETECTION, not prevention: GitHub Free cannot block pushes on a private personal repository (docs/Decisions.md D-013).
# Env: GH_TOKEN, REPO (owner/name), BRANCH, SHA, FORCED (true/false), DELETED (true/false), ACTOR. DRY_RUN=1 prints instead of opening an issue.
set -eu

reason=""
if [ "$BRANCH" = "main" ]; then
  [ "$FORCED" = "true" ] && reason="forced push: history on main was rewritten"
else
  [ "${DELETED:-false}" = "true" ] && { echo "OK: branch $BRANCH deleted (main is the only branch)."; exit 0; }
  reason="push to branch '$BRANCH': Keyboard Run uses only main"
fi

if [ -z "$reason" ]; then
  echo "OK: $SHA on main is a normal (fast-forward) push."
  exit 0
fi

title="[GUARD] Single-branch policy: $reason (by $ACTOR)"
body="The push-guard workflow detected: $reason.

- Branch: \`$BRANCH\`
- Commit: https://github.com/$REPO/commit/$SHA
- Pushed by: $ACTOR

GitHub Free cannot block this on a private repository, so it is reported instead (D-013).
What to do: the project owner reviews it. Work from another branch is brought into main by its author (switch_to_main, then redo or merge the change on main), and the branch is deleted after an archive tag is made.
Never fix a forced push with another force-push: the owner restores the lost commits from someone's clone or an archive/* tag."

if [ "${DRY_RUN:-}" = "1" ]; then
  echo "DRY RUN, would open issue: $title"
  echo "$reason"
else
  gh issue create --repo "$REPO" --title "$title" --label blocker --body "$body"
fi
echo "::error::$reason"
exit 1
