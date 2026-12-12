# Implementation Handoff

Load this reference when a change's promotion PR merges, or when you check whether its handoff can be sent. It defines what the handoff gives the implementation workflow, when you draft it and when you send it. Terms follow the skill's glossary, [CONTEXT.md](../CONTEXT.md).

The handoff is the boundary between this skill and implementation. Draft it at ratification, and send it once the implementation-level check passes. Nothing before it implies that implementation may start.

## Contents

The handoff gives the implementation workflow:

- **The ratified change:** its PRD, TRD and every delta, in `docs/product/features/{feature}/changes/{change}/`. Include the feature-qualified deltas, under `deltas/{target-feature}/`, for each other feature it touches ([changes-and-deltas.md](changes-and-deltas.md#deltas)).
- **Its stories and scenarios** ([below](#stories-and-scenarios)).
- **The affected feature spec** ([below](#affected-feature-spec)).
- **Answers since ratification:** each answer the maintainer approved after the merge, with the question it answers.
- **The foundation documents:** the approved constitution and vision, with their versions.
- **The project's ship signal** and any open release-level questions, with the release checks that must pass before the signal fires: the change's, and the step's when a delivery-plan step fires it.
- **Boundaries:** the non-goals and boundaries from the PRD's provenance record, so the implementation workflow knows what to leave alone.
- **The tagging instruction:** new code for the change links to the change's feature by an `@feature` tag, or by the path convention for a file that can't hold a comment, such as an asset. Code for a feature-qualified delta links to the target feature ([feature-tags.md](feature-tags.md#tagging-new-code)). The feature-tag check validates only that referenced feature IDs exist, so reviewers verify the mapping against the handoff.

### Stories and scenarios

List one link per whole-file entry in the change's deltas, feature-qualified ones included, and one per app-local scenario file the promotion PR listed.

| File | Where to link it |
|------|------------------|
| Added or revised, for the change's own feature | `stories/` or `scenarios/` in the change |
| Added or revised, for another feature | `{target-feature}/stories/` or `{target-feature}/scenarios/` in the change |
| Removed | The root of the feature it leaves, `features/{feature}/` or `features/{target-feature}/`, marked removed. The change holds no copy of it. |

Before you list a path, check that it exists at the promotion PR's merge commit: `git cat-file -e <merge-sha>:<path>`.

### Affected feature spec

Link every document a delta targets, and the overview of each feature a delta touches.

| The delta's entry | What to list |
|-------------------|--------------|
| Units in an existing document | The document |
| A `DOCUMENT` entry that rewrites an existing document, such as the feature overview | The document as it stands at the merge commit, and the delta that rewrites it |
| A `DOCUMENT` entry that writes a new facet spec | The delta, since the document does not exist yet |

A feature's first change has no shipped spec yet. The `DOCUMENT` entries and added units in its deltas describe the spec to be.

### Which commit each link uses

Link the documents; don't copy them.

| Link | Commit |
|------|--------|
| A ratified document | The promotion PR's merge commit. That is what the maintainer ratified, and a later change may already be editing the working copy. |
| An app-local scenario file | The same merge commit, `git show <merge-sha>:<path>` |
| A question answered since ratification | A commit where its row exists: the merge commit if the row was there at ratification, otherwise the commit that added it |
| Its answer | The commit that recorded it |
| An open release-level question | The commit the handoff is sent from, because questions are added and answered after ratification |

### Answers since ratification

An implementation-level question is one the ratified design holds either way, so its answer leaves the design as it was. Record the answer in a PR of its own, which the maintainer approves ([open-question-triage.md](open-question-triage.md)), in the one home that [open-questions.md](open-questions.md#when-a-question-is-answered) gives it.

An answer that changes the meaning of the ratified change is a revision. It is drafted in `shaping/` and ratified again ([change-shaping.md](change-shaping.md#changing-a-ratified-change)), and the handoff waits for it.

## When to draft it

Draft the handoff when the promotion PR merges, from the merge commit, and show it to the maintainer. Don't commit it under `docs/product/`: it repeats what the ratified documents hold, so it is not a product document and has no OKF type.

## When to send it

Questions can be added after the draft was written.

1. Run the [handoff gate in Open-Question Checks](open-question-checks.md) just before sending, including its manual check if 0.1.0 tables are pending.
2. Add the answers approved since the draft.
3. List the open release-level questions and record the commit you ran the check on, which is the commit the handoff is sent from. These questions hold the ship decision, not the handoff:

   ```bash
   python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product {feature}/{change} --level release
   ```

   When a delivery-plan step fires the ship signal, list the questions from the step's check too ([Release Check](open-question-checks.md#the-release-check)). While 0.1.0 tables are pending, use the same `--pending` arguments for these reads, and have the maintainer list the release questions that apply from the skipped tables. The list is advisory for the handoff.
4. Give the handoff to the implementation workflow, for example by filing it as the implementation issue. Filing the issue, posting downstream comments and moving board cards each need the maintainer's approval, whichever workflow does them (`SKILL.md`, GitHub Writes).

## The ship signal and the release check

The handoff names the project's ship signal, the event that makes the change live, such as the implementation PR merging, a release, or a feature flag reaching everyone. Whoever fires the signal runs [the release check](open-question-checks.md#the-release-check) first, on the current tree, not on the handoff's list. The implementation workflow may be the one to fire it, so the handoff carries:

- the release check's command for the change, and the rule that the implementation workflow runs it before the merge when merging the implementation PR is the ship signal;
- when a delivery-plan step fires the signal, the step's check as well, `roadmap.md#<step>`, with the step taken from the ship signal the handoff names;
- while feature folders written with 0.1.0 await modernization, the `--pending` note: each check passes only when it exits 0 and the maintainer, reading those folders' question tables by hand, finds no question that holds the change or the step.

The commands in the handoff use the same `<skill-dir>` form, so whoever fires the signal runs the script from the installed skill.

When the signal fires, a Shipped entry in the feature log records it with its evidence, and canonization follows ([canonization.md](canonization.md)).

## Where the skill stops

The skill stops at the handoff. It does not prescribe how implementation runs, and execution plans stay out of Git. The `delivery-engineering` plugin, or whatever workflow the project uses, takes it from there, scoped to the implementation PR. That workflow may hand back a reviewed PR for a human to merge. That is a different handoff, and it is the implementation workflow's own.

Promotion review checks design authority, delta validity and overlap ([promotion-review.md](promotion-review.md)). Implementation review checks the code against the handoff.

## Template

List one line per file. `{target-feature}` stands for each other feature a feature-qualified delta touches; leave those lines out when there is none.

````markdown
# Handoff: {feature}/{change}

<One sentence: what the change does and why.>

Ratified by promotion PR #<n>, merge commit `<merge-sha>`. Read the ratified documents below at that commit; later answers are linked at their own commits.

## The ratified change

- PRD: `docs/product/features/{feature}/changes/{change}/PRD.md`
- TRD: `docs/product/features/{feature}/changes/{change}/TRD.md`
- Deltas: `docs/product/features/{feature}/changes/{change}/deltas/<facet>.delta.md`, one per document in the change's own feature
- Deltas against other features: `docs/product/features/{feature}/changes/{change}/deltas/{target-feature}/<facet>.delta.md`, one per document

## Stories and scenarios

- `docs/product/features/{feature}/changes/{change}/stories/<story>.md`
- `docs/product/features/{feature}/changes/{change}/scenarios/<scenarios>.feature`
- `docs/product/features/{feature}/changes/{change}/{target-feature}/stories/<story>.md`
- `docs/product/features/{feature}/changes/{change}/{target-feature}/scenarios/<scenarios>.feature`
- Removed: `docs/product/features/{feature}/<stories or scenarios>/<file>` or `docs/product/features/{target-feature}/<stories or scenarios>/<file>`, one per `REMOVED` whole-file entry, or "none"
- App-local: `apps/{surface}/docs/features/{feature}/scenarios/<scenarios>.feature`, or "none"

## Affected feature spec

- `docs/product/features/{feature}/{feature}-spec.md`
- `docs/product/features/{feature}/<facet>.md`, for each `deltas/<facet>.delta.md`
- `docs/product/features/{target-feature}/{target-feature}-spec.md`
- `docs/product/features/{target-feature}/<facet>.md`, for each `deltas/{target-feature}/<facet>.delta.md`
- For a new facet spec a `DOCUMENT` entry writes: "not yet written; see `<delta path>`"
- For an existing document a `DOCUMENT` entry rewrites: its path, then "rewritten by `<delta path>`"

## Answers since ratification

- <question link at a commit where its row exists>: answered in <its home and anchor> at `<sha>`, PR #<m>; or "none"

## Foundation documents

- Constitution v<x.y.z>: `docs/product/constitution.md`
- Vision v<x.y.z>: `docs/product/vision.md`

## Boundaries

<The PRD's non-goals and boundaries, as listed in its provenance record.>

## Feature tags

New code for this change carries `@feature {feature}`, or sits under `features/{feature}/` when the file can't hold a comment; code for a delta against another feature names `{target-feature}` the same way. The feature-tag check validates only that referenced feature IDs exist; reviewers verify this mapping. See the skill's `references/feature-tags.md`.

## Ship signal

<The project's ship signal.> Before firing it, run `python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product {feature}/{change} --level release`; it must exit 0. If merging the implementation PR is the ship signal, run it before that merge.

<If a delivery-plan step fires the ship signal: roadmap.md#<step>, the step the signal executes.> This signal executes the delivery-plan step `roadmap.md#<step>`, so run both checks: the change's, above, and the step's, `python3 "<skill-dir>/scripts/open-questions.py" blocking docs/product roadmap.md#<step> --level release`. Both must exit 0.

<If any feature folder written with 0.1.0 still awaits modernization:> Run each check with one `--pending` for each feature folder written with 0.1.0 still awaiting modernization: <the folders>. The checks skip their 0.1.0 rows, so the maintainer reads the 0.1.0 question tables in those folders by hand: before sending, to list any open release question that applies below, and again before firing. Each check passes only when it exits 0 and the maintainer, after triaging any question that might hold the change or the step, finds none that does. See the skill's `references/open-question-checks.md#pending-010-tables`.

Open release-level questions, as of `<sha>`, the commit this handoff was sent from<, from both checks when a step fires the signal><, and from the 0.1.0 question tables the maintainer reviewed by hand in the folders still awaiting modernization>:

- <link and question, or "none">

When the signal fires, record it, with its evidence, in a Shipped entry in `docs/product/features/{feature}/log.md`.
````

For an optional example, see [a filled handoff for a feature's first change](implementation-handoff-example.md).
