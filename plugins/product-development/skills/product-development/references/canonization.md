# Canonization

Load this reference when a ratified change's ship signal fires, or when a Shipped change is due for canonization. It is the workflow that keeps a feature spec true once its changes ship: recording the ship signal, then five steps that make the shipped change part of the feature spec. Load the [delta contract](changes-and-deltas.md), [delta checks](delta-checks.md) and the [bundle layout and log format](feature-bundles.md). Terms follow the skill's glossary, [CONTEXT.md](../CONTEXT.md).

This is a workflow, not a stage. The change stays in `features/{feature}/changes/{change}/` from ratification until step 4 archives it.

Implementation is not part of it. The handoff ([implementation-handoff.md](implementation-handoff.md)) gives the ratified change to the implementation workflow, `delivery-engineering` or the project's own, and that workflow owns everything from planning to merge, including the file and test evidence for each requirement. Canonization starts when the ship signal fires.

## The ship signal

Each project names its ship signal: the event that makes a change live, such as the implementation PR merging, a release, or a feature flag reaching everyone. Before it fires, whoever fires it runs the release check ([open-questions.md](open-question-checks.md#the-release-check)).

When it fires, record a Shipped entry in the feature log, `features/{feature}/log.md`, with the signal and a link to its evidence. If the feature log already has a Shipped entry for the change, reuse it: canonization resumed after a restart never records the signal twice.

Land the entry on the default branch when the signal fires, before canonization starts, in a commit or PR of its own, with the maintainer's approval, as for any write to GitHub. Until it lands, the repository and the board still record the change as Ratified ([board-mapping.md](board-mapping.md)). An agent that picks the work up later reads the state from the log, not a chat ([how to tell the states apart](change-shaping.md#change-states)).

```markdown
## 2027-03-01

- **Shipped:** working-hours
  - Change: working-hours
  - Ship signal: release 4.4 reached all users.
  - Evidence: [release 4.4](https://example.com/releases/4.4), which includes implementation PR #148
```

Link evidence that outlives canonization: a release, a merged implementation PR, a flag change record. Once the entry lands, the change is Shipped, and canonization is due.

### Canonization order

Several Shipped changes to one feature are canonized one at a time. Changes the overlap check reported are canonized in the order the maintainer recorded for them at the overlap check, in the later change's promotion PR ([delta-checks.md](delta-checks.md#overlap-check)); other changes, in ship order.

Check the recorded order as soon as either of the overlapping changes ships:

- If a change ships while a change ordered before it is still Ratified, ask the maintainer before canonizing the one that shipped.
- If the recorded order otherwise conflicts with the order the changes actually shipped, for example when both ship in one release or the rollout order changed, ask the maintainer which order to use before canonizing either.

Record the answer in the canonization PR's body.

## The five steps

Canonization starts once the Shipped entry is on the default branch. The agent drafts each step and the maintainer decides. Work on a branch for the canonization PR; nothing is applied to the default branch until that PR merges.

### 1. Coverage check

Account for each item in the change as shipped, changed or deferred:

- each spec unit in its deltas: the `ADDED`, `MODIFIED` and `REMOVED` entries;
- each story file;
- each scenario in each scenario file, with its own outcome. The scenarios' outcomes decide the file's entry ([changes-and-deltas.md](changes-and-deltas.md#reconciling-at-canonization));
- each `DOCUMENT` entry;
- each app-local scenario file the deltas list.

Base the accounting on the evidence the Shipped entry links and on what the implementation workflow reports. To find the code that belongs to the feature, use its [feature tags](feature-tags.md). Cite the evidence; don't redo the implementation workflow's own checks. Propose the accounting to the maintainer as a table:

```markdown
| Item | Outcome | Evidence or reason |
|------|---------|--------------------|
| FR-03 | changed | Ships as outside working hours, not as busy (implementation PR #148) |
| FR-04 | deferred | Not in release 4.4 |
```

- **Shipped:** the item went live as ratified.
- **Changed:** it went live with a different meaning. A change in meaning needs the maintainer's approval of the text that shipped. An edit that keeps the meaning, such as clearer wording, is not a change.
- **Deferred:** it did not go live. Each deferred item becomes a shaping item.

**A shaping item** is a shaping document in `shaping/{feature}--{change}/`, with `x-amends: {feature}`, that starts from copies of the deferred text and files and links the archived change. Name the new change for what it delivers. It is shaped, ratified and canonized like any other change; nothing in it is ratified yet. Its delta, once drafted, sets the IDs. A deferred spec unit keeps its old ID in the archive as provenance.

- A deferred addition takes the next free ID, since IDs are never reused ([feature-bundles.md](feature-bundles.md#spec-units)).
- A deferred modification or removal keeps targeting the existing unit's ID: a deferred revision to `FR-02` still modifies `FR-02`.

Then write the reconciled deltas, the deltas to be applied: leave out deferred units, and give changed units the approved text. Reconcile each story file, scenario file and `DOCUMENT` entry, and each app-local scenario file, as [changes-and-deltas.md](changes-and-deltas.md#reconciling-at-canonization) describes. The ratified deltas stay as they were, for the archive. The reconciled deltas are working copies: the canonization PR shows their effect on the feature spec, its body holds the accounting, and the Canonized log entry records the outcome.

### 2. Base check

Run the base check ([delta-checks.md](delta-checks.md#base-check)) on the reconciled deltas against the current feature spec.

If the feature spec has drifted, usually because another change was canonized after this one was ratified, the delta is rebased first, and the maintainer confirms any change in meaning. Write the rebase into the reconciled deltas only: the rebased entry records the unit as it now stands as its base text, and the change's edit on top of it as its new text. A rebased story or scenario file does the same, with the whole file as both. An `ADDED` ID that is now taken is renumbered.

Run it again against the latest feature spec on the default branch just before the canonization PR merges. If a change was canonized in the meantime, rebase again.

### 3. Apply the reconciled deltas

Apply the reconciled deltas to the feature spec. Move or write each story and scenario file they list at the feature root, as its outcome says ([changes-and-deltas.md](changes-and-deltas.md#reconciling-at-canonization)). Restore, delete or rewrite app-local scenario files as the contract says, after its checks ([changes-and-deltas.md](changes-and-deltas.md#app-local-scenario-files)); they don't move.

Check the result before going on:

- The feature spec and the feature-root stories and scenarios describe only what shipped, in durable tense ([feature-bundles.md](feature-bundles.md#durable-tense)).
- Each unit ID appears once across the feature's spec documents.
- Every relative link in text the deltas wrote resolves.
- A feature-root scenario that now fails means the implementation and the spec have diverged. Raise it with the maintainer before the PR merges.

A lineage change may empty another feature's bundle; [feature-bundles.md](feature-bundles.md#splits-and-merges) says when that bundle is deleted and when canonization is refused.

### 4. Archive the change

Move what is left of the change to `changes/archive/YYYY-MM-DD-{change}/`, dated the day of canonization. The ratified deltas keep their payloads: every `Text:`, `New text:` and base text stays as ratified, never the reconciled or rebased text, so the archive shows what the maintainer approved. Deferred story and scenario files stay in the archive, where the shaping item's copies came from. In the archived documents, set OKF `status` from `stable` to `deprecated`, and change no wording.

The move breaks relative links in both directions, so the same PR updates them; a rebased link changes its path, never its label or the text around it:

- **Links into the change** from the rest of the bundle, including the back-links in the target rows of approved deferrals, whose `Deferred from` link points at a question row in the change.
- **Links out of the archived change**, which gain one directory level, including the **Deferred to** links of its deferred rows, which must still reach their open target rows ([open-questions.md](open-questions.md#deferral)).

The open-questions worked example walks both links through this move ([open-questions.md](open-questions.md#worked-example), step 3).

The change is now Canonized. From the project root, regenerate the indexes, then check them, so a link the move broke or a stale index fails here instead of on the default branch:

```bash
python3 "<skill-dir>/scripts/open-questions.py" index --pending {unconverted} docs/product
python3 "<skill-dir>/scripts/okf-profile.py" index --pending {unconverted} docs/product
python3 "<skill-dir>/scripts/open-questions.py" check --pending {unconverted} docs/product
python3 "<skill-dir>/scripts/okf-profile.py" check --pending {unconverted} docs/product
```

`--pending {unconverted}` stands for one `--pending` for each feature folder written with 0.1.0 that awaits modernization, so no command fails on such a folder or writes an index into it ([While modernization is in progress](open-question-conversion.md)). With no such folder, drop it.

The open-questions index drops the archived change's rows, since the change archive is history, and keeps their open target rows. The generator refuses to run while any question link does not resolve.

### 5. Write the feature-log entry

Append a Canonized entry to the feature log in the [log format](feature-bundles.md#feature-log). Link the archive, which outlives canonization, and record:

- **Outcome:** what was applied: the units added, modified and removed, and the files moved to the feature root;
- **Changed in meaning:** each changed item, what shipped instead, why, and the maintainer's approval;
- **Deferred:** each deferred item and the shaping item it went to;
- **Rebased:** each rebased unit, what it had drifted from, and the maintainer's confirmation;
- **Links:** the canonization PR.

Write "Nothing deferred." in the outcome when nothing was, and leave out a field that has nothing to record. A lineage event, such as a merge that deletes a bundle, also gets a lineage-log entry.

## The canonization PR

One PR canonizes one change. It holds the applied deltas, the moved files, the archived change with its rebased links, the links into it, the shaping items for deferrals, the Canonized log entry and the regenerated OKF and open-questions indexes. Its body holds the coverage table, the base-check result with any rebased unit, and the list of shaping items.

Opening it waits for the maintainer's approval, like every write to GitHub (`SKILL.md`, GitHub Writes). The maintainer confirms any change in meaning, any deferred item and any rebased delta before it merges, and the base check runs again just before the merge. When the project tracks changes on a board, the merge moves the change's item to Canonized ([board-mapping.md](board-mapping.md)).

For an optional example, see [a change that shipped in part](canonization-example.md).
