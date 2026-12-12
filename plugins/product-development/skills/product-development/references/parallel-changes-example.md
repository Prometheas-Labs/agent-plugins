# Worked Example: Two Parallel Changes

The `shared-calendars` feature has an `invitations.md` facet spec with three units:

```markdown
### FR-03 Invitation responses

An invitee can accept or decline an invitation. An accepted invitation adds the event to the invitee's calendar.

### FR-04 Invitation delivery

An invitation is delivered to the invitee by email and in the app.

### FR-05 Response visibility

The organizer sees each invitee's response.
```

Two changes are shaped at the same time:

- **`invite-expiry`** adds `FR-12 Invitation expiry` and modifies `FR-03` to add "An expired invitation cannot be accepted."
- **`decline-with-note`** adds `FR-12 Decline notes`, modifies `FR-03` to let an invitee add a note when declining, and modifies `FR-05` so the organizer sees any decline note.

**1. The first promotion PR orders the changes.** The overlap check for `invite-expiry` reports `FR-03` (both modify) and `FR-12` (both add). The maintainer rules that `invite-expiry` goes first and `decline-with-note` renumbers its unit. `invite-expiry` is ratified.

**2. The second promotion PR still overlaps.** `decline-with-note` now adds `FR-13 Decline notes`. The check still reports `FR-03`; the PR records the maintainer's ordering and merges. Both ratified deltas hold the same base text for `FR-03`: the two sentences above.

**3. `invite-expiry` ships and is canonized first.** Its base check passes, so `FR-03` now ends with "An expired invitation cannot be accepted."

**4. `decline-with-note` must be rebased.** Its base check fails on `FR-03`, because the recorded base text lacks that sentence. Applying the delta as ratified would silently drop it. The rebased unit keeps both edits:

```markdown
### FR-03 Invitation responses

An invitee can accept or decline an invitation, and can add a note when declining. An accepted invitation adds the event to the invitee's calendar. An expired invitation cannot be accepted.
```

The maintainer confirms the meaning is unchanged, the base check passes on the rebased delta, and canonization applies it. The archive `changes/archive/2026-12-15-decline-with-note/` keeps the delta as ratified, and the Canonized log entry records the rebase.

The skill's test fixture, `tests/fixtures/two-canonizations/`, runs exactly these two canonizations.
