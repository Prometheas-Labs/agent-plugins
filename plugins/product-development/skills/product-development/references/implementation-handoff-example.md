# Implementation Handoff Example

Promotion PR #87, merge commit `4f2a9c1`, ratified `event-invitations`, the first change of the `shared-calendars` feature. The feature has no shipped spec yet, so its feature overview is metadata-only.

One implementation-level question holds the draft: TRD OQ-1, whether the in-app inbox polls for invitations or the server pushes them. The ratified design holds either way. A spike answers it: the server pushes them. With the maintainer's approval, PR #91 writes the answer into the TRD's Inbox delivery section and removes the row; it merges as `9b1e07d`.

The implementation-level check now exits 0 on `9b1e07d`, and with the maintainer's approval the handoff is filed as the implementation issue. It pins the ratified documents to `4f2a9c1` and the answer to `9b1e07d`:

````markdown
# Handoff: shared-calendars/event-invitations

An organizer invites people to an event and sees each response: the first version of shared calendars.

Ratified by the event-invitations promotion PR #87, merge commit `4f2a9c1`. Read the ratified documents below at that commit; later answers are linked at their own commits.

## The ratified change

- PRD: `docs/product/features/shared-calendars/changes/event-invitations/PRD.md`
- TRD: `docs/product/features/shared-calendars/changes/event-invitations/TRD.md`
- Deltas: `docs/product/features/shared-calendars/changes/event-invitations/deltas/shared-calendars-spec.delta.md` and `docs/product/features/shared-calendars/changes/event-invitations/deltas/invitations.delta.md`
- Deltas against other features: none

## Stories and scenarios

- `docs/product/features/shared-calendars/changes/event-invitations/stories/US-001-respond-to-invitation.md`
- `docs/product/features/shared-calendars/changes/event-invitations/scenarios/invitation-responses.feature`
- Removed: none
- App-local: none

## Affected feature spec

This is the feature's first change, so there is no shipped spec yet.

- `docs/product/features/shared-calendars/shared-calendars-spec.md`: metadata-only; rewritten by `docs/product/features/shared-calendars/changes/event-invitations/deltas/shared-calendars-spec.delta.md`, whose `DOCUMENT` entry completes it.
- `invitations.md`: not yet written; see `docs/product/features/shared-calendars/changes/event-invitations/deltas/invitations.delta.md`. Its `DOCUMENT` entry and added units, FR-01 and FR-02, write the invitations facet spec.

## Answers since ratification

- TRD OQ-1, `docs/product/features/shared-calendars/changes/event-invitations/TRD.md#oq-1` at `4f2a9c1`, poll or push: answered in the TRD's Inbox delivery section at `9b1e07d`, in PR #91 recording the inbox delivery answer. The server pushes new invitations.

## Foundation documents

- Constitution v1.0.0: `docs/product/constitution.md`
- Vision v1.0.0: `docs/product/vision.md`

## Boundaries

Reminders are not part of this change.

## Feature tags

New code for this change carries `@feature shared-calendars`, or sits under `features/shared-calendars/` when the file can't hold a comment. The feature-tag check validates only that referenced feature IDs exist; reviewers verify this mapping.

## Ship signal

Release 3.0 reaching all users. Before widening the release to everyone, run `python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product shared-calendars/event-invitations --level release`; it must exit 0.

Open release-level questions, as of `9b1e07d`, the commit this handoff was sent from:

- `docs/product/features/shared-calendars/changes/event-invitations/PRD.md#oq-1`: Does release 3.0 wait until invitation emails are translated into every supported language?
- `docs/product/open-questions.md#oq-1`: Must invitation emails meet each region's rules for sender addresses before they go out?

When the signal fires, record it, with its evidence, in a Shipped entry in `docs/product/features/shared-calendars/log.md`.
````

The skill's test fixture, `tests/fixtures/handoff/`, holds the bundle as the promotion PR left it, and `tests/lifecycle-review-handoff.bats` runs the send condition on it.
