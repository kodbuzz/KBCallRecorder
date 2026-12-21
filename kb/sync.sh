#!/usr/bin/env bash
# KB Call Recorder fork: rebuild the fork's main branch from the newest upstream main
# plus the fork patches in kb/patches. Run by .github/workflows/kb-sync-build.yml.
#
# The new main commit is a snapshot: upstream tree + kb patches + the fork's own files
# (kb/, KB-FORK.md, .github/workflows). Upstream's workflows are left out on purpose, so the
# push never changes workflow files and the default GITHUB_TOKEN can push it.
#
# Inputs (env): GH_TOKEN, GITHUB_REPOSITORY, GITHUB_OUTPUT, FORCE_BUILD (true/false)
# Outputs: commit=<sha to build>, build=<true|false>
set -euo pipefail

UPSTREAM_URL="https://github.com/kitsumed/ShizuCallRecorder.git"
ISSUE_TITLE="Upstream sync needs attention"

git config user.name "github-actions[bot]"
git config user.email "41898283+github-actions[bot]@users.noreply.github.com"

BASE=$(git rev-parse HEAD)
OLD_UP=$(cat kb/UPSTREAM_COMMIT)
git remote add upstream "$UPSTREAM_URL" 2>/dev/null || true
git fetch --quiet --no-tags upstream main
UP=$(git rev-parse upstream/main)
echo "Fork main: $BASE"
echo "Upstream main: $UP (last synced: $OLD_UP)"

report_problem() {
  # Always leave the reason in the run summary and as an error annotation, then try to open
  # (or update) an issue. If issues are turned off or the call fails, the run still says why.
  local body="$1"
  { echo "## $ISSUE_TITLE"; echo; echo "$body"; } >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
  echo "::error title=$ISSUE_TITLE::$(printf '%s' "$body" | head -n 1)"
  local num=""
  num=$(gh issue list --repo "$GITHUB_REPOSITORY" --state open --search "\"$ISSUE_TITLE\" in:title" --json number --jq '.[0].number // empty' 2>/dev/null) || num=""
  if [ -n "$num" ]; then
    gh issue comment "$num" --repo "$GITHUB_REPOSITORY" --body "$body" \
      || echo "::warning::Could not comment on issue #$num; see the run summary."
  else
    gh issue create --repo "$GITHUB_REPOSITORY" --title "$ISSUE_TITLE" --body "$body" \
      || echo "::warning::Could not open an issue (are Issues turned on in the repository settings?); see the run summary."
  fi
}

if [ "$UP" != "$OLD_UP" ]; then
  git log --oneline "$OLD_UP..$UP" > "$RUNNER_TEMP/upstream-log.txt" || true
  # Keep the fork's own files from the current main.
  OWN="$RUNNER_TEMP/own"
  rm -rf "$OWN" && mkdir -p "$OWN"
  cp -a kb KB-FORK.md "$OWN/"
  mkdir -p "$OWN/workflows" && cp -a .github/workflows/. "$OWN/workflows/"

  # Index and work tree = upstream main, then drop upstream's workflows.
  git read-tree -u --reset "$UP"
  git rm -rqf --ignore-unmatch .github/workflows
  rm -rf .github/workflows

  # Apply the fork patches (3-way, so small upstream changes nearby still apply).
  for p in "$OWN"/kb/patches/*.patch; do
    if ! out=$(git apply --3way --index "$p" 2>&1); then
      echo "$out"
      report_problem "$(printf 'The daily sync could not apply fork patch `%s` on upstream commit %s.\n\nNothing was pushed or released; the fork keeps its last build. The patch needs to be updated by hand.\n\n```\n%s\n```\n\nUpstream commits since the last sync:\n```\n%s\n```' "$(basename "$p")" "$UP" "$out" "$(cat "$RUNNER_TEMP/upstream-log.txt")")"
      exit 1
    fi
  done

  # Show the fork's name in app texts that name the running app (all languages, also new ones).
  python3 "$OWN/kb/rename-strings.py"
  git add -A app/src/main/res

  # Put back the fork's own files.
  cp -a "$OWN/kb" "$OWN/KB-FORK.md" .
  mkdir -p .github/workflows && cp -a "$OWN/workflows/." .github/workflows/
  echo "$UP" > kb/UPSTREAM_COMMIT
  git add -A kb KB-FORK.md .github/workflows

  TREE=$(git write-tree)
  # Single parent on purpose: bringing upstream history in would also bring commits that
  # change upstream's workflow files, which the default GITHUB_TOKEN is not allowed to push.
  NEW=$(git commit-tree "$TREE" -p "$BASE" -m "Sync upstream ${UP:0:7} + kb fork patches

Upstream commits since ${OLD_UP:0:7}:
$(cat "$RUNNER_TEMP/upstream-log.txt")")
  git push --quiet origin "$NEW:refs/heads/main"
  git reset --quiet --hard "$NEW"
  echo "Pushed new main: $NEW"
fi

HEAD_SHA=$(git rev-parse HEAD)
CUR_UP=$(cat kb/UPSTREAM_COMMIT)
# A release is cut only when the upstream commit differs from the one in the latest release
# (or on a forced manual run). Changes to the fork's own patches or files alone are not
# released; they ship with the next release that an upstream change triggers.
LAST_TARGET=$(gh api "repos/$GITHUB_REPOSITORY/releases/latest" --jq .target_commitish 2>/dev/null || echo none)
LAST_UP=none
if [ "$LAST_TARGET" != "none" ]; then
  LAST_UP=$(git show "$LAST_TARGET:kb/UPSTREAM_COMMIT" 2>/dev/null || echo none)
fi
BUILD=false
if [ "${FORCE_BUILD:-false}" = "true" ] || [ "$CUR_UP" != "$LAST_UP" ]; then BUILD=true; fi
echo "Latest release: $LAST_TARGET (upstream $LAST_UP); current upstream $CUR_UP; build now: $BUILD"
{ echo "commit=$HEAD_SHA"; echo "build=$BUILD"; } >> "$GITHUB_OUTPUT"
