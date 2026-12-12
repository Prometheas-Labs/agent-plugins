# Delta Checks

Load this reference with the [delta contract](changes-and-deltas.md) for promotion and canonization. Follow its [stop rules](changes-and-deltas.md#when-to-stop) throughout.

## Overlap check

The overlap check finds concurrent changes that target the same spec units, so the maintainer can sequence or combine them before either is ratified.

**When:** when a change's promotion PR is prepared, and again just before it merges. The design-level open-questions check runs at the same two points ([ratification.md](ratification.md#1-prepare-the-promotion-pr)).

**Compare** the change's deltas with every other change that has not been canonized and touches a feature the deltas touch. For each such feature, read:

- its ratified and shipped changes, in `features/{feature}/changes/`;
- its changes in `shaping/{feature}--*/`;
- its open promotion PRs;
- any change to another feature whose feature-qualified deltas target it.

Compare units by feature and ID: `FR-01` in `shared-calendars` and `FR-01` in `calendar-links` are two units. Compare changes by feature and name: `calendar-links/link-expiry` and `shared-calendars/link-expiry` are two changes.

**Report every unit that:**

- another change also modifies or removes;
- another change adds with the same ID, even when the two units mean different things;
- is added with an ID the receiving feature's spec or change archive already uses;
- is a whole-file unit, or an app-local scenario path, that another change also touches.

Report to the maintainer in the promotion PR, with this table or one line saying that no overlap was found:

```markdown
| Unit | This change | Other change | Other change's state |
|------|-------------|--------------|----------------------|
| FR-03 | modifies | invite-expiry modifies | Ratified |
| FR-12 | adds "Decline notes" | invite-expiry adds "Invitation expiry" | Ratified |
```

**Resolve:** the maintainer either orders the changes, so the later one is rebased at its canonization, or combines them into one change. When two changes add the same ID, one of them is always renumbered before its promotion PR merges.

## Base check

The base check finds drift between a delta's base text and the current feature spec, so the delta can be rebased before canonization overwrites anything.

**When:** at canonization, before the deltas are applied, and again just before the canonization PR merges, against the latest feature spec on the default branch.

**Check** each delta entry against the feature it targets: the change's own feature, or the feature a feature-qualified delta names.

| Entry | Passes when |
|-------|-------------|
| `MODIFIED` or `REMOVED` unit | The recorded base text matches the unit in the feature spec, ignoring trailing whitespace |
| `MODIFIED` or `REMOVED` whole-file unit | The base text matches the file at the feature root |
| `DOCUMENT` that writes a document | The document does not exist yet |
| `DOCUMENT` that rewrites a document | The document matches the base text |
| `ADDED` unit | No unit in the target feature's spec has its ID, unless the same change removes that ID from that feature ([a move](changes-and-deltas.md#moving-a-unit)). Its `Section:` anchor matches one heading, or is a plain title that matches none ([Format](changes-and-deltas.md#format)). |
| `ADDED` whole-file unit | No file exists at its path at the feature root |

With every delta applied, each ID must also appear once across the feature's spec documents. Two entries that add the same free ID, in different facets or the same one, fail. A move leaves exactly one copy.

**When an entry fails**, apply nothing until it is fixed. Rebase an entry whose base text has drifted. Renumber an `ADDED` ID that is now taken, with the PRD's references to it. Stop for anything else.

**Rebase** a drifted entry ([whole files](changes-and-deltas.md#reconciling-at-canonization) work the same way):

1. Write the change's edit again on top of the unit as it now stands, so the result keeps both the other change's edits and this one's.
2. Get the maintainer to confirm any change in meaning.
3. Apply the rebased text at canonization. The archive keeps the deltas as they were ratified.
4. Record the rebase in the Canonized log entry.

For an optional walkthrough of overlap, renumbering and rebasing, see [Two parallel changes](parallel-changes-example.md).
