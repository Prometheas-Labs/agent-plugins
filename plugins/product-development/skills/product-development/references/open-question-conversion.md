# Pending 0.1.0 Open Questions

Load this note when using open-questions commands while 0.1.0 feature folders await modernization.

Until the last feature folder written with 0.1.0 is converted ([modernization.md](modernization.md)), the folders still in that layout hold 0.1.0 question tables, which fail every command. Until then, run every command, the gates' `blocking` checks included, with one `--pending` for each folder still in the 0.1.0 layout:

```bash
python3 "<skill-dir>/scripts/open-questions.py" blocking --pending {unconverted} docs/product {feature}/{change} --level design
```

For a gate, also apply the [manual check](open-question-checks.md#pending-010-tables).

## What the commands do with `--pending`

| Content | Handling |
|---------|----------|
| Everything outside the pending folders, converted folders included | Validated in full: tables, question links and the index |
| A table in a pending folder | Not validated |
| A row in a table still in the 0.1.0 format | Skipped |
| A valid row in a pending folder | Counts: it is indexed, and `blocking` sees it |
| A question link, or a Blocks target that names a document, between a pending folder and anything outside the pending folders, in either direction | Checked |
| A question link or Blocks target between pending folders, or within one | Not validated where it stands. A link that a valid row puts in the generated index must still resolve, or `index` and `check` refuse to run. |

The commands refuse, with exit status 2, a `--pending` that names a folder not in the 0.1.0 layout. That is a folder with a feature overview, `{feature}-spec.md`, or a `changes/` directory, one with no `PRD.md`, or one whose `PRD.md` or `TRD.md` has front matter. `scripts/okf-profile.py` takes the same `--pending` ([okf-profile.md](okf-profile.md#checks)).

After the last conversion, run the commands without `--pending`.
