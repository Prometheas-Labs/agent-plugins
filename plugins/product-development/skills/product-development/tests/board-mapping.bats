#!/usr/bin/env bats

# Tests for the installed GitHub Projects helper against a stub gh.

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
PROJECTS="$SCRIPT_DIR/scripts/github-projects.sh"
FIXTURES="$SCRIPT_DIR/tests/fixtures/board-mapping"

setup() {
  export FIXTURES
  export GH_WRITES="$BATS_TEST_TMPDIR/gh-writes"
  export GH_CALLS="$BATS_TEST_TMPDIR/gh-calls"
  : > "$GH_WRITES"
  : > "$GH_CALLS"
  export GH_FAIL="" GH_SWAP=""
  export OWNER=example-org PROJECT=7 REPO=example-org/calendar SINGLE_REPO_BOARD=""
  mkdir "$BATS_TEST_TMPDIR/bin"
  {
    printf '#!/usr/bin/env bash\n'
    declare -f gh_stub
    printf 'gh_stub "$@"\n'
  } > "$BATS_TEST_TMPDIR/bin/gh"
  chmod +x "$BATS_TEST_TMPDIR/bin/gh"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}

projects() {
  "$PROJECTS" "$@"
}

# Stands in for gh. It accepts only the exact calls the helper makes for
# project 7 of example-org, so a changed flag fails the test. Read commands
# answer with a fixture shaped like current gh output and apply --jq through
# jq, as gh does; board writes are recorded in $GH_WRITES instead of run.
# Every call, less its --jq filter, is logged to $GH_CALLS.
#   GH_FAIL=<glob>        calls matching it fail as a network error would
#   GH_SWAP=<key>:<file>  serve fixture <file> in place of <key>
gh_stub() {
  local filter="" key i call=()
  local args=("$@")
  for ((i = 0; i < ${#args[@]}; i++)); do
    if [ "${args[i]}" = "--jq" ]; then
      filter="${args[i + 1]}"
      i=$((i + 1))
    else
      call+=("${args[i]}")
    fi
  done
  local cmd="${call[*]}"
  local pulls='repos/example-org/calendar/pulls'
  local list_re="^api --paginate $pulls\\?state=open&per_page=100\$"
  local files_re="^api --paginate $pulls/([0-9]+)/files\$"
  local commits_re="^api --paginate $pulls/([0-9]+)/commits\$"
  local pull_re="^api $pulls/([0-9]+)\$"
  echo "$cmd" >> "$GH_CALLS"
  if [ -n "$GH_FAIL" ] && [[ "$cmd" == $GH_FAIL ]]; then
    echo "gh stub: HTTP 502 for: gh $cmd" >&2
    return 1
  fi
  if [ "$cmd" = "project view 7 --owner example-org --format json" ]; then
    key=project-view
  elif [ "$cmd" = "project field-list 7 --owner example-org --format json" ]; then
    key=field-list
  elif [ "$cmd" = "project item-list 7 --owner example-org --limit 1000 --format json" ]; then
    key=item-list
  elif [[ "$cmd" =~ ^project\ item-edit\ --id\ [^\ ]+\ --project-id\ [^\ ]+\ --field-id\ [^\ ]+\ --single-select-option-id\ [^\ ]+$ ]]; then
    echo "$cmd" >> "$GH_WRITES"
    return 0
  elif [[ "$cmd" =~ ^pr\ view\ ([0-9]+)\ --repo\ example-org/calendar\ --json\ title,body,closingIssuesReferences$ ]]; then
    key="pr-view-${BASH_REMATCH[1]}"
  elif [[ "$cmd" =~ $list_re ]]; then
    key=pr-list
  elif [[ "$cmd" =~ $files_re ]]; then
    key="pr-files-${BASH_REMATCH[1]}"
  elif [[ "$cmd" =~ $commits_re ]]; then
    key="pr-commits-${BASH_REMATCH[1]}"
  elif [[ "$cmd" =~ $pull_re ]]; then
    key="pr-${BASH_REMATCH[1]}"
  else
    echo "gh stub: unexpected call: gh $cmd" >&2
    return 2
  fi
  [ -n "$GH_SWAP" ] && [ "${GH_SWAP%%:*}" = "$key" ] && key="${GH_SWAP#*:}"
  [ -f "$FIXTURES/$key.json" ] || { echo "gh stub: no fixture $key for: gh $cmd" >&2; return 2; }
  jq -r "${filter:-.}" "$FIXTURES/$key.json"
}

@test "the drift listing reads Spec state from the key gh exports for the field" {
  run projects board_items
  [ "$status" -eq 0 ]
  grep -qxF $'PVTI_recurring\tIssue\texample-org/calendar\t201\tshared-calendars/recurring-invitations\tRatified' <<< "$output"
  grep -qxF $'PVTI_busy\tDraftIssue\t\t\tshared-calendars/busy-status (show busy, hide details)\tShaping' <<< "$output"
  grep -qxF $'PVTI_expiry_pr\tPullRequest\texample-org/calendar\t214\tshared-calendars/invite-expiry\tnone' <<< "$output"
  [ "$(grep -c . <<< "$output")" -eq 8 ]
}

@test "item_id matches only issue and draft items, never a pull request" {
  # Issue #210 and promotion PR #214 share the title; only the issue counts.
  run projects item_id shared-calendars/invite-expiry
  [ "$status" -eq 0 ]
  [ "$output" = "PVTI_expiry" ]
  SINGLE_REPO_BOARD=yes
  run projects item_id shared-calendars/busy-status
  [ "$status" -eq 0 ]
  [ "$output" = "PVTI_busy" ]
}

@test "item_id matches a draft item only once the board is confirmed as single-repository" {
  # A draft item has no repository; on a shared board it could be another's.
  SINGLE_REPO_BOARD=""
  run projects item_id shared-calendars/busy-status
  [ "$status" -ne 0 ]
  grep -q 'PVTI_busy' <<< "$output"
  SINGLE_REPO_BOARD=no
  run projects set_spec_state shared-calendars/busy-status Ratified
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
  # time-zones has an issue and a draft: an unconfirmed draft still blocks.
  run projects item_id shared-calendars/time-zones
  [ "$status" -ne 0 ]
  grep -q 'PVTI_zones_2' <<< "$output"
}

@test "item_id matches an issue only in the change's repository" {
  # The board also holds example-org/calendar-web#57 with the same title.
  run projects item_id shared-calendars/invite-expiry
  [ "$status" -eq 0 ]
  [ "$output" = "PVTI_expiry" ]
  REPO=example-org/calendar-web
  run projects item_id shared-calendars/invite-expiry
  [ "$status" -eq 0 ]
  [ "$output" = "PVTI_expiry_web" ]
  # GitHub repository names are case-insensitive.
  REPO=Example-Org/Calendar
  run projects item_id shared-calendars/invite-expiry
  [ "$status" -eq 0 ]
  [ "$output" = "PVTI_expiry" ]
}

@test "item_id fails unless exactly one item matches" {
  SINGLE_REPO_BOARD=yes
  run projects item_id shared-calendars/time-zones
  [ "$status" -ne 0 ]
  grep -q 'PVTI_zones_1' <<< "$output"
  run projects item_id shared-calendars/no-such-change
  [ "$status" -ne 0 ]
  # A prefix of an identity is not a match.
  run projects item_id shared-calendars/invite
  [ "$status" -ne 0 ]
}

@test "set_spec_state writes once for one eligible item and never otherwise" {
  run projects set_spec_state shared-calendars/invite-expiry "In review"
  [ "$status" -eq 0 ]
  # The whole write log: one write, so a repeated write fails too.
  [ "$(cat "$GH_WRITES")" = "project item-edit --id PVTI_expiry --project-id PVT_kwDOexample7 --field-id PVTSSF_spec_state --single-select-option-id OPT_in_review" ] \
    || { echo "writes: $(cat "$GH_WRITES")" >&2; return 1; }
  : > "$GH_WRITES"
  run projects set_spec_state shared-calendars/time-zones Ratified
  [ "$status" -ne 0 ]
  run projects set_spec_state shared-calendars/no-such-change Ratified
  [ "$status" -ne 0 ]
  run projects set_spec_state shared-calendars/invite-expiry Approved
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
}

@test "board helpers stop when the board listing holds fewer items than the board" {
  GH_SWAP='item-list:item-list-truncated'
  run projects board_items
  [ "$status" -ne 0 ]
  grep -q 'listed 1 of 1200 items' <<< "$output"
  # The one listed item would match, but a truncated listing can hide a duplicate.
  run projects item_id shared-calendars/invite-expiry
  [ "$status" -ne 0 ]
  run projects set_spec_state shared-calendars/invite-expiry Ratified
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
}

@test "board helpers stop with a non-zero exit when a read fails" {
  GH_FAIL='project item-list *'
  run projects board_items
  [ "$status" -ne 0 ]
  run projects set_spec_state shared-calendars/invite-expiry Ratified
  [ "$status" -ne 0 ]
  GH_FAIL='project field-list *'
  run projects set_spec_state shared-calendars/invite-expiry Ratified
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
  GH_FAIL='api --paginate */pulls/230/files'
  run projects promotion_change 230
  [ "$status" -ne 0 ]
  run projects promotion_prs
  [ "$status" -ne 0 ]
  GH_FAIL='api --paginate */pulls?state=open*'
  run projects promotion_prs
  [ "$status" -ne 0 ]
}

@test "promotion_prs lists open pull requests page by page" {
  run projects promotion_prs
  [ "$status" -eq 0 ]
  grep -qxF 'api --paginate repos/example-org/calendar/pulls?state=open&per_page=100' "$GH_CALLS"
}

@test "promotion_prs finds renamed and rewritten promotions of one change" {
  run projects promotion_prs
  [ "$status" -eq 0 ]
  # 214 moves its files with git renames; 230 is a removal plus an addition.
  # 222 promotes nothing; 233 moves one change's files into another change.
  [ "$output" = $'214\tshared-calendars/invite-expiry\n230\tcalendar-links/embed' ] \
    || { echo "got: $output" >&2; return 1; }
}

@test "promotion_change stops when it reads fewer files than the pull request changed" {
  run projects promotion_change 214
  [ "$status" -eq 0 ]
  [ "$output" = "shared-calendars/invite-expiry" ]
  grep -qxF 'api repos/example-org/calendar/pulls/214' "$GH_CALLS"
  # The REST files endpoint lists at most 3,000 files.
  GH_SWAP='pr-214:pr-214-over-cap'
  run projects promotion_change 214
  [ "$status" -ne 0 ]
  grep -q 'read 4 of 3500 files' <<< "$output"
  GH_SWAP=""
  GH_FAIL='api */pulls/214'
  run projects promotion_change 214
  [ "$status" -ne 0 ]
}

@test "closing_refs passes plain references and flags every way a merge closes an issue" {
  run projects closing_refs 214
  [ "$status" -eq 0 ]
  [ -z "$output" ] || { echo "got: $output" >&2; return 1; }
  # 230: a closing keyword in a commit message and a Development-sidebar link.
  run projects closing_refs 230
  grep -qxF 'commit 2a4c6e8: Closes #301' <<< "$output"
  grep -qxF 'closes on merge: https://github.com/example-org/calendar/issues/301' <<< "$output"
  # 233: a closing keyword in the PR body, with a cross-repository reference.
  run projects closing_refs 233
  grep -qxF 'title or body: Fixes example-org/calendar#305' <<< "$output"
}

@test "closing_refs reads every commit through the paginated REST API" {
  run projects closing_refs 230
  [ "$status" -eq 0 ]
  grep -qxF 'api repos/example-org/calendar/pulls/230' "$GH_CALLS"
  grep -qxF 'api --paginate repos/example-org/calendar/pulls/230/commits' "$GH_CALLS"
  grep -qxF 'pr view 230 --repo example-org/calendar --json title,body,closingIssuesReferences' "$GH_CALLS"
}

@test "closing_refs treats a failed or incomplete read as not cleared" {
  GH_FAIL='api --paginate */pulls/214/commits'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  GH_FAIL='pr view 214 *'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  GH_FAIL='api */pulls/214'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  # The REST endpoint lists at most 250 commits: fewer read than the PR holds.
  GH_FAIL=""
  GH_SWAP='pr-214:pr-214-over-cap'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  grep -q 'read 1 of 300 commits' <<< "$output"
}

@test "promotion_pr_closers names the promotion PR and the issue each reference closes" {
  run projects promotion_pr_closers
  [ "$status" -eq 0 ]
  [ "$output" = "Promotion PR #230 (calendar-links/embed): closes on merge: https://github.com/example-org/calendar/issues/301
Promotion PR #230 (calendar-links/embed): commit 2a4c6e8: Closes #301" ] \
    || { echo "got: $output" >&2; return 1; }
  GH_FAIL='api --paginate */pulls/230/commits'
  run projects promotion_pr_closers
  [ "$status" -ne 0 ]
}

@test "set_spec_state cannot write if the project lookup fails or omits its ID" {
  GH_FAIL='project view *'
  run projects set_spec_state shared-calendars/invite-expiry Ratified
  [ "$status" -ne 0 ]
  GH_FAIL=""
  GH_SWAP='project-view:project-without-id'
  run projects set_spec_state shared-calendars/invite-expiry Ratified
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
}

@test "closing_refs only needs the repository and rejects incomplete PR metadata" {
  unset OWNER PROJECT
  run projects closing_refs 214
  [ "$status" -eq 0 ]
  GH_SWAP='pr-view-214:pr-view-without-closing-issues'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  GH_SWAP='pr-view-214:pr-view-without-body'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  GH_SWAP='pr-214:pr-without-counts'
  run projects closing_refs 214
  [ "$status" -ne 0 ]
  run projects promotion_change 214
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
}

@test "a board listing without the total count cannot authorize a state write" {
  GH_SWAP='item-list:item-list-without-count'
  run projects set_spec_state shared-calendars/invite-expiry Ratified
  [ "$status" -ne 0 ]
  [ ! -s "$GH_WRITES" ]
}

@test "invalid invocations fail before any GitHub call" {
  run projects set_spec_state shared-calendars/invite-expiry
  [ "$status" -eq 2 ]
  run projects closing_refs bad
  [ "$status" -eq 2 ]
  unset REPO
  run projects promotion_prs
  [ "$status" -eq 2 ]
  [ ! -s "$GH_CALLS" ]
}
