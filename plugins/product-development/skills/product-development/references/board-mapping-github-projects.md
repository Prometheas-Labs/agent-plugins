# Board Mapping: GitHub Projects Operations

Load this reference with [board-mapping.md](board-mapping.md) for GitHub Projects events, drift checks and promotion closing-reference checks. For initial setup or before adding an item, also load [GitHub Projects Setup](board-mapping-github-projects-setup.md). Terms follow the skill's glossary, [CONTEXT.md](../CONTEXT.md).

Every GitHub write, including any `gh project` write or the helper's `set_spec_state` command, waits for the maintainer's approval of that write. Read-only commands need no approval.

## Project configuration

If `gh` lacks the `project` scope, follow [GitHub Projects authorization](board-mapping-github-projects-setup.md#authorization) before running any `gh project` command.

Set the project, owner and repository once per session. Use `@me` for a project you own. Set `SINGLE_REPO_BOARD=yes` only after the maintainer confirms the board is dedicated to this repository ([draft items](board-mapping-github-projects-setup.md#add-items)).

```sh
export OWNER=<org-or-user>
export PROJECT=<project-number>
export REPO=<owner>/<repo>
export SINGLE_REPO_BOARD=no
```

`REPO` is the repository whose `docs/product/` holds the changes. Every `gh pr` and REST call names it, so the reads work from any directory. For promotion closing checks alone, only `REPO` is required.

## Installed helpers

Run `"<skill-dir>/scripts/github-projects.sh"` from the installed skill (requires Bash, `gh` and `jq`). The helper uses the `spec state` key exported by `gh project item-list` for the field named exactly `Spec state`. A failed or incomplete read exits non-zero. Treat it as unchecked, stop, report the failure and do not act on any partial output.

| Command | What it does |
|---------|--------------|
| `board_items` | List item ID, content type, repository, number, title and Spec state, tab-separated. Fail if the listing does not match the board's item count. |
| `item_id <feature>/<change>` | Find exactly one eligible item by title equal to that identity or starting with it and a space. Match an issue only from `REPO` (case-insensitive), never a PR. An unconfirmed matching draft blocks the lookup. |
| `set_spec_state <feature>/<change> <state>` | After approval, edit the one matching item. If there is no match, there are duplicates, or the field or option cannot be read, stop before writing. The maintainer resolves missing and duplicate items as drift. |
| `promotion_change <pr-number>` | Print the change a PR promotes. |
| `promotion_prs` | List each open promotion PR and the change it promotes, tab-separated. |
| `closing_refs <pr-number>` | Report closing keywords and linked issues. |
| `promotion_pr_closers` | Report each closing reference in open promotion PRs, with the PR and change. |

Propose each write with the item's repository and number, as `board_items` prints them, such as `example-org/calendar#210` for the invitation-expiry issue.

## Event moves

Each move follows [Board moves](board-mapping.md#board-moves). The evidence is what the agent checks before proposing the move:

| Event | Evidence | Spec state |
|-------|----------|-----------|
| The maintainer asks to track an idea | The idea in `docs/product/ideas/` on the default branch | Idea |
| The idea moves to shaping | `docs/product/shaping/{feature}--{change}/` on the default branch | Shaping |
| The promotion PR opens or reopens | `gh pr view <n> --repo "$REPO" --json state` says `OPEN`, and the [closing-references check](#closing-references) passes | In review |
| The promotion PR closes without merging | `gh pr view <n> --repo "$REPO" --json state` says `CLOSED`; the change is still in `shaping/` | Shaping |
| The promotion PR merges | `gh pr view <n> --repo "$REPO" --json state` says `MERGED`; the change is in `features/{feature}/changes/{change}/` | Ratified |
| The Shipped entry lands | A `Shipped: {change}` entry in `features/{feature}/log.md` on the default branch | Shipped |
| The canonization PR merges | The change is in `features/{feature}/changes/archive/YYYY-MM-DD-{change}/` | Canonized |
| The drop lands | The change's directory is gone, and `features/log.md` has its `Dropped change` entry | Dropped |
| A promotion PR closes, and the change is dropped | The shaping directory is gone, and `features/log.md` has both the `Promotion PR closed without merging` entry, outcome Dropped, and the `Dropped change` entry | Dropped |

A promotion PR also needs the [closing-references check](#closing-references), run again just before it merges.

Once the evidence holds, propose the write, and on approval run, for example:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/invite-expiry "Ratified"
```

## Closing references

A promotion PR must not close the change's issue when it merges ([One item per change](board-mapping.md#one-item-per-change)). Check the PR title and body, commit messages and the issues linked to close on merge, including Development-sidebar links. A closing keyword in the body or in a commit that lands on the default branch can close the issue. It reads the commits from the REST API, page by page, and stops if it read fewer than the pull request holds (the endpoint lists at most 250).

Run it when the promotion PR opens or reopens, and again just before the maintainer merges, since commits and links can change in between.

```sh
"<skill-dir>/scripts/github-projects.sh" closing_refs <n>
```

| `closing_refs` | What to do |
|----------------|------------|
| Exits non-zero, even when it printed nothing | The PR is not cleared. Report the failed read and propose no move. |
| Exits 0 with no output | The check passes. |
| Exits 0 and prints anything | Ask the maintainer to fix it before merging: change the keyword to a plain reference in the title or body, reword the commit, or remove the issue from the Development sidebar. |

A squash merge writes a new commit message, edited in the merge dialog. It must hold no closing keyword either.

## Correcting drift

Run a drift check when the maintainer asks, before a planning or review session, or whenever an item's Spec state looks wrong.

1. List the board:

   ```sh
   "<skill-dir>/scripts/github-projects.sh" board_items
   ```

   If it exits non-zero, the board was not read in full: stop and report. Drift found in a partial listing would be wrong.

2. Derive each change's state from the repository: paths under `docs/product/ideas/`, `shaping/` and each feature's `changes/` and `changes/archive/`, the Shipped entries in each feature log, and the lineage log. List the open promotion PRs and the change each promotes:

   ```sh
   "<skill-dir>/scripts/github-projects.sh" promotion_prs
   ```

   A pull request counts as a promotion only when files leave `shaping/{feature}--{change}/` and arrive in `features/{feature}/changes/{change}/` for the same change. A promotion PR shows that move because it opens only once the change is in `shaping/` on the default branch ([ratification.md](ratification.md#1-prepare-the-promotion-pr)). A pull request that adds a change straight to `features/` shows no such move and is not detected.

   `promotion_change` finds the move in the REST API, where a renamed file carries both `previous_filename` and `filename`. Don't use `gh pr list --json files` for this: it gives one path per renamed file, so it can't show the move. `promotion_change` stops if it read fewer files than the pull request's `changed_files`, since the files endpoint lists at most 3,000.

   Check that no promotion PR would close an issue:

   ```sh
   "<skill-dir>/scripts/github-projects.sh" promotion_pr_closers
   ```

   Each line names the promotion PR, the change, and the closing reference; each `closes on merge` line gives the URL of the issue that would close. That issue may not be the one tracking the change: a closing reference can name any issue. A promotion PR must close none, so report every line as in [Closing references](#closing-references), naming the issue it would close.

   If `promotion_pr_closers` exits non-zero, a read failed: report which, and treat the PRs as not cleared.

3. Compare. Drift is any of: an item whose Spec state differs from the repository's state; a change with no item; an item that matches no change; a change with two items; a pull request on the board as a change's item.

4. Report each drift as a table (item with its repository and number, board value, repository value, evidence) and propose one write per row. Run no `gh project` write until the maintainer approves. Then apply the approved rows only:

   ```sh
   "<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/decline-with-note "Ratified"
   ```

   To take a pull request off the board, after approval, delete its item; `board_items` prints the item ID:

   ```sh
   gh project item-delete "$PROJECT" --owner "$OWNER" --id <item-id>
   ```

5. List the board again and confirm each corrected item now matches the repository.

For an optional [GitHub Projects walkthrough](board-mapping-github-projects-example.md), see how the evidence and approvals apply to one board.
