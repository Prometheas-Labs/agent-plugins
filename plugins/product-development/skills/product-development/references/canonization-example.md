# Canonization Worked Example

The `availability` feature of a shared-calendar product lets members see when others are free. Its `free-busy.md` facet spec has `FR-01 Free/busy sharing` and `FR-02 Busy blocks`. Two changes were ratified close together:

- **`tentative-events`** modifies `FR-02` so a tentative event shows as a tentative block.
- **`working-hours`** adds `FR-03 Working hours` ("Others see the time outside those hours as busy"), adds `FR-04 Working hours across time zones`, modifies `FR-02` to show the start and end of the member's working day, and adds `stories/US-002-set-working-hours.md`, `stories/US-003-working-hours-while-travelling.md` and `scenarios/working-hours.feature`. The scenario file has two scenarios: time outside working hours shows as busy, and working hours follow a time-zone change.

The overlap check at `working-hours`' promotion PR reported `FR-02`, and the maintainer ordered `tentative-events` first. `tentative-events` shipped and was canonized on 2027-02-01, so `FR-02` now ends with "A tentative event shows as a tentative block."

**The ship signal.** Release 4.4 reaches all users. A commit to the default branch adds the Shipped entry shown in [The ship signal](canonization.md#the-ship-signal) to the feature log, linking the release, which includes PR #148 implementing working hours. `working-hours` is Shipped and stays in `changes/working-hours/`.

**1. Coverage check.** The working-hours implementation PR and the release notes show what went live. The agent proposes, and the maintainer decides:

| Item | Outcome | Evidence or reason |
|------|---------|--------------------|
| FR-02 | shipped | Release 4.4 |
| FR-03 | changed | Time outside working hours shows as outside working hours, apart from busy blocks. Shown as busy, a member looked booked every evening. |
| `scenarios/working-hours.feature`: Time outside working hours shows as busy | changed | Ships with FR-03's approved meaning |
| `stories/US-002-set-working-hours.md` | shipped | Release 4.4 |
| FR-04 | deferred | Not in release 4.4 |
| `stories/US-003-working-hours-while-travelling.md` | deferred | Not in release 4.4 |
| `scenarios/working-hours.feature`: Working hours follow a time-zone change | deferred | Not in release 4.4 |

The maintainer approves the new meaning of `FR-03` and of the first scenario. The reconciled delta carries the approved `FR-03`:

```markdown
### FR-03 Working hours

A member sets the hours of their working day. Others see the time outside those hours as outside working hours, shown apart from busy blocks.
```

The file is partly shipped, so its entry for `scenarios/working-hours.feature`, still one whole-file unit, carries `Text:` with the first scenario only, rewritten to the approved meaning. `FR-04`, `US-003` and the time-zone scenario are left out, and they start the shaping item `shaping/availability--travel-time-zones/`: a shaping document with `x-amends: availability` that quotes `FR-04` and the time-zone scenario, a copy of `US-003`, and a link to the archived change. `FR-04` stays with the archived change as provenance; the follow-up's delta will add the requirement as `FR-05`, the next free ID.

**2. Base check.** It fails on `FR-02`: the recorded base text lacks the sentence `tentative-events` added. Applying the delta as ratified would drop that sentence. The reconciled delta is rebased:

```markdown
### FR-02 Busy blocks

Others see a member's busy times as blocks, without event details, and the start and end of the member's working day. A tentative event shows as a tentative block.
```

The maintainer confirms the meaning is unchanged: both edits stand. The base check passes on the reconciled deltas.

**3. Apply.** `free-busy.md` gains `FR-03` as approved and the rebased `FR-02`. `US-002` moves to `stories/`, and `scenarios/working-hours.feature` is written with its shipped scenario only. Nothing about time zones reaches the feature spec or the feature root.

**4. Archive.** The change moves to `changes/archive/2027-03-08-working-hours/`. Its delta is the ratified one, `FR-03` still reading "as busy" and `FR-04` still listed, with `status: deprecated`. `US-003` and the two-scenario `scenarios/working-hours.feature` stay in the archive. `working-hours` is Canonized.

**5. Log.** PR #152 canonizes the working-hours change and appends:

```markdown
## 2027-03-08

- **Canonized:** working-hours
  - Change: [working-hours](changes/archive/2027-03-08-working-hours/)
  - Outcome: Added FR-03, `stories/US-002-set-working-hours.md` and the first scenario of `scenarios/working-hours.feature`; modified FR-02.
  - Changed in meaning: FR-03 and the first scenario of `scenarios/working-hours.feature`. Time outside working hours shows as outside working hours, apart from busy blocks, instead of as busy: shown as busy, a member looked booked every evening. The maintainer approved the change in the canonization PR.
  - Deferred: FR-04, `stories/US-003-working-hours-while-travelling.md` and the time-zone scenario of `scenarios/working-hours.feature`, which release 4.4 did not include. They start the shaping item `shaping/availability--travel-time-zones/`.
  - Rebased: FR-02 had drifted since ratification, when tentative-events added "A tentative event shows as a tentative block." The rebased FR-02 keeps that sentence and adds the working day. The maintainer confirmed the meaning is unchanged.
  - Links: working-hours canonization PR #152
```

The skill's test fixture, `tests/fixtures/canonization/`, runs this example.
