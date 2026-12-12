# Open-Question Checks

Run these commands from the project root using the installed skill. `<skill-dir>` is the directory holding this skill's `SKILL.md`.

| Gate | When to run | Checked levels |
|------|-------------|-------------|
| [Promotion](ratification.md#1-prepare-the-promotion-pr) | During preparation and again just before the maintainer merges | `design` |
| [Handoff](implementation-handoff.md#when-to-send-it) | Just before sending | `design`, `implementation` |
| [Release Check](#the-release-check) | Before firing the ship signal or executing a delivery-plan step | `design`, `implementation`, `release` |

The checks are cumulative. At each gate, an open question at any listed level, or at `none yet`, blocks if it names the target. An approved deferral satisfies the check. A still-open design question at handoff was added after ratification and needs a decision before work goes on.

```bash
# Promotion
python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product {feature}/{change} --level design

# Handoff
python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product {feature}/{change} --level implementation
```

The command must exit 0. On exit 1, fix reported errors such as an invalid table, link or target. Work through any questions it lists with the maintainer ([open-question-triage.md](open-question-triage.md)), then run it again.

## Pending 0.1.0 tables

While 0.1.0 feature folders await modernization, use one `--pending {unconverted}` per pending folder on every command ([syntax and validation](open-question-conversion.md)). The commands skip the 0.1.0 rows, which are absent from the index, the check output and the triage listing.

A gate passes only when the command exits 0 **and** the maintainer reads every 0.1.0 question table present in the `PRD.md` or `TRD.md` of each pending folder by hand and finds no question that holds the target. The maintainer triages any that might.

## The release check

Run it before the ship signal fires for a ratified change, and before a step in the delivery plan is executed:

```bash
# Before a change's ship signal fires.
python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product {feature}/{change} --level release

# Before a delivery-plan step is executed.
python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product roadmap.md#<step> --level release
```

- When a delivery-plan step fires a change's ship signal, both checks must pass.
- Whoever fires the ship signal runs the check, on the current tree. When merging the implementation PR is the ship signal, the implementation workflow runs it before that merge.
