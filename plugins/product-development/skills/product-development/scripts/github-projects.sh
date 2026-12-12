#!/usr/bin/env bash
# GitHub Projects helpers. Only set_spec_state writes to GitHub.
# Each helper assumes the caller has checked the repository event and obtained
# the maintainer's approval for any write it requests.

# board_items: one line per item: item ID, content type, repository, number,
# title, Spec state. Stops if the listing holds fewer items than the board.
board_items() {
  gh project item-list "$PROJECT" --owner "$OWNER" --limit 1000 --format json --jq '
    if (.items | type) != "array" or (.totalCount | type) != "number"
    then error("board_items: missing items or total count")
    elif (.items | length) != .totalCount
    then error("board_items: listed \(.items | length) of \(.totalCount) items")
    else .items[] | [.id, .content.type, .content.repository, .content.number,
                     .content.title, (."spec state" // "none")] | @tsv
    end'
}

# item_id <feature>/<change>: the ID of the one item whose title is that
# identity or starts with it and a space: an issue in $REPO, with the
# repository name compared case-insensitively, or a draft item when
# SINGLE_REPO_BOARD=yes. Fails unless exactly one matches, and fails when a
# draft item matches on a board not confirmed as single-repository.
item_id() {
  local items rows ids
  items=$(board_items) || return 1
  rows=$(printf '%s\n' "$items" | awk -F'\t' -v want="$1" -v repo="$REPO" '
    (($2 == "Issue" && tolower($3) == tolower(repo)) || $2 == "DraftIssue") &&
    ($5 == want || index($5, want " ") == 1) { print $2, $1 }')
  if [ "$SINGLE_REPO_BOARD" != yes ] && grep -q '^DraftIssue ' <<< "$rows"; then
    echo "item_id $1: draft item matches, but the board is not confirmed as $REPO's alone:" \
      $(awk '$1 == "DraftIssue" { print $2 }' <<< "$rows") >&2
    return 1
  fi
  ids=$(awk '{ print $2 }' <<< "$rows")
  if [ "$(printf '%s' "$ids" | grep -c .)" -ne 1 ]; then
    echo "item_id $1: want one issue in $REPO or draft item, found:" ${ids:-none} >&2
    return 1
  fi
  printf '%s\n' "$ids"
}

# set_spec_state <feature>/<change> <state>: set the change's one item to that
# state. Writes nothing unless the item and the state's option are both found.
set_spec_state() {
  local item field project_id field_id option
  item=$(item_id "$1") || return 1
  project_id=$(gh project view "$PROJECT" --owner "$OWNER" --format json --jq '.id // empty') || return 1
  field=$(gh project field-list "$PROJECT" --owner "$OWNER" --format json --jq '
    [.fields[] | select(.name == "Spec state")]
    | if length == 1 then .[0] else error("expected one Spec state field") end') || return 1
  field_id=$(jq -er '.id | strings | select(length > 0)' <<< "$field") || return 1
  option=$(jq -er --arg state "$2" '
    [.options[] | select(.name == $state) | .id | strings | select(length > 0)]
    | if length == 1 then .[0] else error("expected one Spec state option named " + $state) end
  ' <<< "$field") || return 1
  if [ -z "$project_id" ]; then
    echo "set_spec_state: project ID is empty" >&2
    return 1
  fi
  gh project item-edit --id "$item" --project-id "$project_id" \
    --field-id "$field_id" --single-select-option-id "$option"
}

# promotion_change <pr-number>: the change a pull request promotes, as
# {feature}/{change}. A file counts when it leaves shaping/{feature}--{change}/
# (renamed away or removed) and one arrives in features/{feature}/changes/{change}/
# (renamed in or added), for the same feature and change. Exits non-zero when
# it reads fewer files than the pull request changed.
promotion_change() {
  local total moves got
  total=$(gh api "repos/$REPO/pulls/$1" --jq .changed_files) || return 1
  if ! [[ "$total" =~ ^[0-9]+$ ]]; then
    echo "promotion_change $1: missing or invalid changed_files count" >&2
    return 1
  fi
  # One "file" line per file read, then one line per move out of shaping or into changes.
  moves=$(gh api --paginate "repos/$REPO/pulls/$1/files" --jq '.[]
    | "file",
      (select(.status == "renamed" or .status == "removed")
       | (.previous_filename // .filename)
       | capture("^docs/product/shaping/(?<dir>[^/]+)/") | "from \(.dir)"),
      (select(.status == "renamed" or .status == "added")
       | .filename | select(startswith("docs/product/features/") and (contains("/changes/archive/") | not))
       | capture("^docs/product/features/(?<f>[^/]+)/changes/(?<c>[^/]+)/")
       | "to \(.f)--\(.c) \(.f)/\(.c)")') || return 1
  got=$(grep -cx 'file' <<< "$moves")
  if [ "$got" -ne "$total" ]; then
    echo "promotion_change $1: read $got of $total files; check the rest by hand" >&2
    return 1
  fi
  printf '%s\n' "$moves" |
    awk '$1 == "from" { from[$2] = 1 } $1 == "to" { to[$2] = $3 }
         END { for (dir in to) if (dir in from) print to[dir] }' | sort
}

# closing_refs <pr-number>: everything that would close an issue when the pull
# request merges: closing keywords in its title, body or commit messages, and the
# issues GitHub links to close (keywords and Development-sidebar links).
# Prints nothing when the pull request uses plain references only. Exits
# non-zero when a read fails or misses commits: the PR is then not cleared.
closing_refs() {
  local closers total commits got
  closers='def closers: [scan("(?i)\\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?):?\\s+(?:https://github\\.com/[\\w.-]+/[\\w.-]+/issues/|(?:[\\w.-]+/[\\w.-]+)?#)[0-9]+")] | .[];'
  total=$(gh api "repos/$REPO/pulls/$1" --jq .commits) || return 1
  if ! [[ "$total" =~ ^[0-9]+$ ]]; then
    echo "closing_refs $1: missing or invalid commits count" >&2
    return 1
  fi
  # One bare SHA line per commit read, then one line per closing keyword in it.
  commits=$(gh api --paginate "repos/$REPO/pulls/$1/commits" --jq "$closers"'
    .[] | .sha[0:7] as $sha | $sha, (.commit.message | closers | "commit \($sha): \(.)")') || return 1
  got=$(grep -cv '^commit ' <<< "$commits")
  if [ "$got" -ne "$total" ]; then
    echo "closing_refs $1: read $got of $total commits; check the rest by hand" >&2
    return 1
  fi
  gh pr view "$1" --repo "$REPO" --json title,body,closingIssuesReferences --jq "$closers"'
    if (.title | type) != "string" or (.body | type) != "string" or (.closingIssuesReferences | type) != "array"
    then error("closing_refs: incomplete pull request view")
    else ((.title, .body) | closers | "title or body: \(.)"),
         (.closingIssuesReferences[] | "closes on merge: \(.url)")
    end' || return 1
  grep '^commit ' <<< "$commits" || true
}

# promotion_prs: each open promotion PR and the change it promotes, tab-separated
promotion_prs() {
  local prs pr changes
  prs=$(gh api --paginate "repos/$REPO/pulls?state=open&per_page=100" \
    --jq '.[].number') || return 1
  while read -r pr; do
    [ -n "$pr" ] || continue
    changes=$(promotion_change "$pr") || return 1
    [ -z "$changes" ] || printf '%s\n' "$changes" | awk -v pr="$pr" '{ print pr "\t" $0 }'
  done <<< "$prs"
}

# promotion_pr_closers: each closing reference in an open promotion PR, one per
# line, prefixed with the PR and the change it promotes. Prints nothing when
# every promotion PR is cleared.
promotion_pr_closers() {
  local rows pr change refs
  rows=$(promotion_prs) || return 1
  while IFS=$'\t' read -r pr change; do
    [ -n "$pr" ] || continue
    refs=$(closing_refs "$pr") || return 1
    [ -z "$refs" ] || printf '%s\n' "$refs" | awk -v p="Promotion PR #$pr ($change): " '{ print p $0 }'
  done <<< "$rows"
}

usage() {
  cat >&2 <<'EOF'
Usage: github-projects.sh COMMAND [ARGUMENTS]

Board commands (OWNER and PROJECT required):
  board_items
  item_id <feature>/<change>
  set_spec_state <feature>/<change> <state>

Pull request commands:
  promotion_change <pr-number>
  closing_refs <pr-number>
  promotion_prs
  promotion_pr_closers

Set REPO to owner/repo for all commands except board_items. Set
SINGLE_REPO_BOARD=yes only once the maintainer confirms draft items are safe.
EOF
}

command=${1:-}
case "$command:$#" in
  board_items:1|item_id:2|set_spec_state:3)
    if [ -z "${OWNER:-}" ] || ! [[ "${PROJECT:-}" =~ ^[1-9][0-9]*$ ]]; then
      echo "$command: OWNER and a numeric PROJECT are required" >&2
      exit 2
    fi
    ;;
  promotion_change:2|closing_refs:2)
    if ! [[ "$2" =~ ^[1-9][0-9]*$ ]]; then
      echo "$command: a numeric pull request number is required" >&2
      exit 2
    fi
    ;;
  promotion_prs:1|promotion_pr_closers:1) ;;
  *)
    usage
    exit 2
    ;;
esac
if [ "$command" != board_items ] && ! [[ "${REPO:-}" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
  echo "$command: REPO must be owner/repo" >&2
  exit 2
fi
shift
"$command" "$@"
