# GitHub Projects Walkthrough

This optional walkthrough uses the [GitHub Projects operations](board-mapping-github-projects.md) for a shared calendar. Its board, project 7 owned by `example-org`, holds one item per change, all from the repository `example-org/calendar` (`OWNER=example-org`, `PROJECT=7`, `REPO=example-org/calendar`). The walkthrough shows the moves that need more than the [event table](board-mapping-github-projects.md#event-moves). In each, the agent proposes the writes and runs the commands once the maintainer approves.

### An idea becomes a change

The invitation-expiry tracking issue #210 is on the board at Idea, titled with the idea's ID, `invite-expiry`. The maintainer moves the idea to `docs/product/shaping/shared-calendars--invite-expiry/`, and that commit lands on the default branch. The item becomes a change: the agent proposes retitling the tracking issue to `shared-calendars/invite-expiry` and moving it to Shaping.

```sh
gh issue edit 210 --repo "$REPO" --title "shared-calendars/invite-expiry"
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/invite-expiry "Shaping"
```

### Promotion PR closed without merging

The invitation-expiry promotion PR #214 opens, and the item moves to In review. Then the maintainer closes the promotion PR without merging: the expiry window needs more work. The change is still in `shaping/`, so the agent proposes Shaping, and on approval runs:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/invite-expiry "Shaping"
```

The next commit to the default branch that touches `docs/product/` adds to `features/log.md`:

```markdown
## 2026-11-03

- **Promotion PR closed without merging:** shared-calendars/invite-expiry
  - Reason: The expiry window was undecided; organizers asked for a per-calendar setting.
  - PR: #214 (promotion PR for invitation expiry)
  - Outcome: Returned to shaping
```

### In review again

The maintainer reworks the change on the promotion PR's branch, adding a per-calendar expiry window, and reopens the original promotion PR:

```sh
gh pr reopen 214 --repo "$REPO"
```

The agent checks that the promotion PR is open again and still closes nothing:

```sh
gh pr view 214 --repo "$REPO" --json state --jq .state
```

```text
OPEN
```

```sh
"<skill-dir>/scripts/github-projects.sh" closing_refs 214
```

The closing-references check exits 0 and prints nothing. The agent proposes moving the item back to In review, and once the maintainer approves:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/invite-expiry "In review"
```

### Ratified

Just before the merge, the agent reruns the closing-references check, and it exits 0 with no output. Then the invitation-expiry promotion PR #214 merges, and the item moves to Ratified. The invitation-expiry tracking issue stays open because the promotion PR closes no issue.

### Shipped

The project's ship signal is a release reaching all users. Release 2.4.0 does, with the implementation from PR #231 (build invitation expiry). Nothing moves yet: the repository still says Ratified. PR #236 (record invite-expiry shipped) adds the Shipped entry to `features/shared-calendars/log.md`:

```markdown
## 2026-11-24

- **Shipped:** invite-expiry
  - Change: invite-expiry
  - Ship signal: Release 2.4.0 reached all users.
  - Evidence: https://github.com/example-org/calendar/releases/tag/v2.4.0
```

Once the Shipped entry merges, the agent proposes Shipped, citing the entry, and once the maintainer approves:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/invite-expiry "Shipped"
```

Canonization is now due.

### Canonized

The canonization PR #240 (canonize invite-expiry) merges. The change is in `features/shared-calendars/changes/archive/2026-12-01-invite-expiry/`, and the feature log has its Canonized entry. The agent proposes Canonized, and closing the invitation-expiry tracking issue #210 because canonization is complete:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/invite-expiry "Canonized"
gh issue close 210 --repo "$REPO" --reason completed
```

### Dropped

The maintainer withdraws `shared-calendars/recurring-invitations` while it is Ratified. PR #244 (drop recurring-invitations) deletes `features/shared-calendars/changes/recurring-invitations/` and adds its `Dropped change` entry to `features/log.md`. Once the PR recording the drop merges, the agent proposes Dropped and closing its issue, #201 (recurring invitations), as not planned:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/recurring-invitations "Dropped"
gh issue close 201 --repo "$REPO" --reason "not planned"
```

### Drift

A teammate drags `shared-calendars/decline-with-note` to Shipped after its implementation PR merges. The drift check finds no Shipped entry for `decline-with-note` in the feature log, so the repository says Ratified. The agent reports:

| Item | Board | Repository | Evidence |
|------|-------|------------|----------|
| `shared-calendars/decline-with-note` (decline-note tracking issue `example-org/calendar#198`) | Shipped | Ratified | `features/shared-calendars/changes/decline-with-note/`; no `Shipped: decline-with-note` entry in `features/shared-calendars/log.md` |

It proposes setting the item back to Ratified, and asks whether the project's ship signal has fired. If it has, recording the Shipped entry is repository work, through the Ship Signal and Canonization workflow; the item moves to Shipped once that entry lands. The maintainer approves the correction:

```sh
"<skill-dir>/scripts/github-projects.sh" set_spec_state shared-calendars/decline-with-note "Ratified"
```
