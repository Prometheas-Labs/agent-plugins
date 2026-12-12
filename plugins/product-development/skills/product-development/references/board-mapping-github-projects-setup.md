# GitHub Projects Setup

Load this reference to set up a board or before adding an item. The [operations reference](board-mapping-github-projects.md) gives the project configuration and GitHub write approval rule.

## Authorization

`gh` needs the `project` scope. Check with `gh auth status`; if the scope is missing, tell the maintainer that the next command opens a browser authorization for GitHub Projects access, then run:

```sh
gh auth refresh -s project
```

## Board configuration

Set and export the variables from [Project configuration](board-mapping-github-projects.md#project-configuration). For a new board, set `PROJECT` after creation below.

For a new board, create the project, keep its number in `PROJECT`, and link it to the repository. For an existing board, skip to the field. Pass the bare repository name to `--repo`: `gh` looks it up under the project's owner. With `OWNER=@me`, a full `OWNER/REPO` fails `gh`'s check that both name the same owner, because `@me` is not a login.

```sh
PROJECT=$(gh project create --owner "$OWNER" --title "<Product> changes" --format json --jq .number)
export PROJECT
gh project link "$PROJECT" --owner "$OWNER" --repo <repo>
```

Add the "Spec state" field, a single-select field whose options are the seven change states in order:

```sh
gh project field-create "$PROJECT" --owner "$OWNER" --name "Spec state" \
  --data-type SINGLE_SELECT \
  --single-select-options "Idea,Shaping,In review,Ratified,Shipped,Canonized,Dropped"
```

### Turn off automation

Before adding any item, take these steps. Add no item until every check passes.

1. On this project, turn off every workflow in [Built-in workflows](#built-in-workflows), Sync with issue status included.
2. List every project that holds the change's issue, not only this one. An issue can sit on several projects, and a workflow on any of them can close it.

   ```sh
   gh issue view <n> --repo "$REPO" --json projectItems --jq '.projectItems[].title'
   ```

   The listing shows only the projects the `gh` token can read. A project the token can't see, such as one owned by another organization, is left out, so an empty listing does not prove the issue is on no other project. Unless the maintainer confirms that the token can read every project that could hold the issue, ask the maintainer to confirm which projects hold it.
3. Ask the maintainer to confirm that Auto-close issue, Sync with issue status and Auto-add sub-issues to project are off on each project that holds the issue, and on each project that holds its parent issue, if it has one. Auto-add sub-issues to project adds an issue to a project through its parent.

### Add items

Add one item per change, titled with the change's identity. Track the change with an issue, or with a draft item when it has no issue.

Use a draft item only on a board dedicated to one repository. A draft item has no repository, so on a board shared by several, two repositories' changes with the same identity can't be told apart. Export `SINGLE_REPO_BOARD=yes` only after the maintainer confirms that the board holds this repository's changes and no other's. Until then, the [operations helpers](board-mapping-github-projects.md#installed-helpers) match no draft item, and stop when a draft item carries the change's identity.

```sh
# An issue that tracks the change
gh project item-add "$PROJECT" --owner "$OWNER" --url https://github.com/<owner>/<repo>/issues/<n>

# A draft item
gh project item-create "$PROJECT" --owner "$OWNER" \
  --title "shared-calendars/invite-expiry" --body "Change: docs/product/shaping/shared-calendars--invite-expiry/"
```

Never add a promotion PR to the board.

## Built-in workflows

GitHub Projects' built-in workflows write only the **Status** field. Spec state is a separate field, so no built-in workflow can set it. Never hold spec states in **Status**, and never rename **Status** to "Spec state": the workflows would then write spec states on events that don't define them, such as marking a change done when a pull request merges.

Writing only **Status** does not make them safe. Each one still changes a change's item without the maintainer's approval: it sets the item's **Status**, adds or archives the item, or closes the change's issue.

Turn off every built-in workflow and sync that can change a change's item, on the project that holds the changes, before adding any item ([Turn off automation](#turn-off-automation)). GitHub's defaults change over time, so check each one in the project's Workflows settings rather than trusting a default:

| Workflow | What it changes | Set to |
|----------|-----------------|--------|
| Item added to project | Sets **Status** on each item added | Off |
| Item reopened | Sets **Status** when a change's issue reopens | Off |
| Item closed | Sets **Status** when a change's issue closes, such as at canonization | Off |
| Pull request merged | Sets **Status** on pull request items, which never belong on this board | Off |
| Pull request linked to issue | Sets **Status** on the change's issue item when a pull request links the issue | Off |
| Code changes requested | Sets **Status** on pull request items | Off |
| Code review approved | Sets **Status** on pull request items | Off |
| Auto-close issue | Closes an issue when its item's **Status** reaches the trigger value, so moving a card closes the change's issue | Off |
| Auto-add to project | Adds matching issues and pull requests to the board | Off |
| Auto-add sub-issues to project | Adds an issue's sub-issues to the board when the issue is on it, so a change's issue can arrive through its parent | Off |
| Auto-archive items | Archives matching items | Off |
| Sync with issue status | Keeps an issue's status and its items' **Status** in step: closing the issue moves its card, and moving a card to a matching option can close or reopen the issue | Off |

Sync with issue status sits under Workflows, in the Statuses group, or in the **Status** field's settings.

GitHub can't exempt single items from these workflows: only Auto-add and Auto-archive take filters, and a filter still lets a matching change's item through. If the implementation workflow needs them, isolate it: give changes a project of their own with every workflow off, and run the delivery workflows on another project.

A change's issue may also sit on that other project, but there Auto-close issue or Sync with issue status would close the issue when its card moves. Turn both off on every project that holds a change's issue, or keep the issue off that project.

GitHub Actions and other automation must not write Spec state, or add, archive or close a change's item, either.
