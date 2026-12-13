# Modernization Worked Example

The `event-reminders` feature of a shared-calendar product reminds members before events on a calendar they share. Under 0.1.0 its folder holds a PRD and a TRD, both `**Status:** Implemented` and created 2026-04-20, each with a two-row changelog; story `US-001`; and `scenarios/event-reminders.feature`. `docs/plans/2026-04-22-event-reminders.md` is the committed implementation plan. `docs/product/AGENTS.md` and `README.md` are as 0.1.0 installed them, with the project's own conventions added; setup rewrites them from the current templates and keeps those conventions. A second 0.1.0 folder, `features/calendar-sharing/`, waits for its own modernization PR; this PR's checks name it with `--pending`, and its PRD has no `**Created:**` header, so its archive will take the date of its changelog's initial row, 2026-03-02. The event-reminders PRD lists four requirements:

| ID | Requirement | What the code does |
|----|-------------|--------------------|
| FR-1 | A push notification before each event | Shipped |
| FR-2 | The reminder arrives 30 minutes before the event starts | Sends it 10 minutes before |
| FR-3 | No reminder for a declined event | Shipped |
| FR-4 | SMS for members without the app | Never shipped |

Its Problem section also cites a March 2026 survey and says competing shared-calendar apps remind only the event's creator.

**1. Archive.** The PRD and TRD move unchanged to `features/event-reminders/changes/archive/2026-04-20-initial/`.

**2. Derive.** `event-reminders-spec.md` and the facet spec `reminders.md` state FR-1, FR-2 and FR-3, with their original IDs. `US-001` and `scenarios/event-reminders.feature` both assert the 30-minute lead time, and both hold an SMS item that never shipped: an unchecked acceptance criterion and a scenario. They reach the feature root with the FR-2 ruling applied and the SMS items split off to the change in step 4. Nothing about SMS reaches the feature spec.

**3. Rule.** FR-2 is a mismatch. The plan records a usability test in which five of six testers had forgotten a reminder that arrived 30 minutes ahead. The maintainer rules the code right, and FR-2 reads "The reminder arrives 10 minutes before the event starts." The ruling applies to `US-001`'s criterion and the lead-time scenario, which state 10 minutes and 13:50. The ruling is a Decision entry; it is not consequential, so no ADR.

**4. Carry forward.** FR-4 starts `shaping/event-reminders--sms-reminders/`: a shaping document that quotes FR-4 and the PRD's privacy note, a draft delta that adds the requirement as FR-5, since FR-4 stays with the archive, and the split `US-001` and scenario file, each with its SMS item added back and listed in the delta as a `MODIFIED` whole-file unit. The PRD's open question on SMS consent, OQ-1, moves to the shaping document's Open Questions table, and the link to it from `US-001`'s SMS criterion is rebased from `../PRD.md#oq-1` to `../sms-reminders.md#oq-1`. The TRD's link to the question, `PRD.md#oq-1`, still resolves in the archive. `calendar-sharing`'s PRD keeps its 0.1.0 Open Questions table; the open-questions commands skip it, named with `--pending`. The change is not ratified; it needs its own promotion PR.

**5. Convert.** The four changelog rows become four Recorded in 0.1.0 entries under 2026-04-20 and 2026-05-11. The survey and the competitor detail go to `research/2026-03-16-reminder-survey.md`.

**6. Move plans out.** The plan's lead-time finding is already the ruling's reason, and its note that the SMS provider contract was never signed goes to the shaping document.

**7. Retire.** The maintainer approves retiring the plan, and the event-reminders modernization PR #160 deletes it. The log ends:

```markdown
## 2026-12-02

- **Decision:** FR-2 reminder lead time
  - Mismatch: The original PRD says the reminder arrives 30 minutes before the event starts; the shipped code sends it 10 minutes before.
  - Ruling: The code is right. FR-2, `US-001` and the lead-time scenario state the 10-minute lead time.
  - Reason: In a usability test on 2026-04-28, five of six testers had forgotten a reminder that arrived 30 minutes ahead by the time the event started.
  - Ruled by: the maintainer, in the event-reminders modernization PR #160
- **Modernized:** event-reminders
  - Archive: [2026-04-20-initial](changes/archive/2026-04-20-initial/), the original PRD and TRD, byte for byte and without front matter
  - Feature spec: FR-1, FR-2 and FR-3 in `reminders.md`, derived from the shipped code and the original documents; `stories/US-001-get-reminded.md` and `scenarios/event-reminders.feature` at the feature root, with the FR-2 ruling applied and without the SMS criterion and scenario
  - Carried forward: FR-4, SMS reminders, never shipped, with the SMS criterion of `US-001` and the SMS scenario. It starts the change `shaping/event-reminders--sms-reminders/`; its approval under 0.1.0 does not carry over.
  - Open questions: the PRD's OQ-1, on SMS consent, moved to the shaping document as its OQ-1; the link from `US-001` was rebased
  - Research: the March 2026 survey and the comparison with competing apps went to `research/2026-03-16-reminder-survey.md`
  - Retired: `docs/plans/2026-04-22-event-reminders.md`, once its lead-time finding was in the FR-2 decision and its SMS note in the shaping document. The maintainer approved the retirement in the event-reminders modernization PR #160.
  - Links: event-reminders modernization PR #160
```

The skill's test fixture, `tests/fixtures/modernization/`, holds this example before and after, and `tests/modernization.bats` checks the result.
