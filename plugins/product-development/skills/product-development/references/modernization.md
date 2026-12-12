# Modernization

Load this reference when a project has specs written with version 0.1.0 of this skill. In 0.1.0, each feature was a folder, `docs/product/features/{feature}/`, holding one PRD and one TRD edited in place, each with a status field and a changelog table, beside its stories and scenarios. Implementation plans and design documents were committed under `docs/plans/`. Modernization converts that folder into a feature bundle ([feature-bundles.md](feature-bundles.md)), separating shipped behavior, approved unbuilt work and drafts. Terms follow the skill's glossary, [CONTEXT.md](../CONTEXT.md); "feature folder" here means the 0.1.0 layout, never a feature bundle.

A codebase with no specs at all is a retrofit, not a modernization: see [retrofit.md](retrofit.md).

## How it runs

Convert one feature folder at a time, in one pull request per folder, the modernization PR. The agent drafts each step and the maintainer decides: the maintainer rules on every mismatch between the documents and the code, and approves every retirement. Nothing is converted automatically. Opening the modernization PR waits for the maintainer's approval, like every write to GitHub (`SKILL.md`, GitHub Writes), and the maintainer merges it.

Until the last folder is converted, the folders still in the 0.1.0 layout fail the profile checks, because their documents have no front matter, and the open-questions checks, because their question tables use the 0.1.0 columns. Each modernization PR therefore regenerates indexes and runs the checks with one `--pending` for each feature folder still in the 0.1.0 layout other than the one it converts. `--pending {unconverted}` in the commands below stands for that list.

- The commands skip only the feature folders they name and check everything else, the features converted earlier included.
- Never name the folder being converted, or one converted earlier: both scripts refuse a folder that is not in the 0.1.0 layout.
- The gates run the same way meanwhile, and a gate needs more than exit 0: the maintainer also reads the question tables the commands skip and finds no question that holds the target ([pending-table gate](open-question-checks.md#pending-010-tables)).
- After the last conversion nothing is pending, and the whole bundle is checked ([Finishing the modernization PR](#finishing-the-modernization-pr)).

### Before step 1

- Follow [0.1.0 upgrade preparation](upgrade-preparation.md) for the scaffold, foundation and guidance files.
- **Gather the folder's material:** its `PRD.md`, `TRD.md`, `stories/` and `scenarios/`; surface-specific scenarios under `apps/{surface}/docs/features/{feature}/scenarios/`; plans and design documents under `docs/plans/` that concern the feature; decision ledgers from spikes; engineering notes; and the code, its tests and release history, which show what shipped.
- **Account for each requirement** in the original documents, with evidence from the code, tests or releases: shipped as written, shipped but different from the documents (a mismatch, step 3), or never shipped (step 4). Ask the maintainer where the evidence is thin. The accounting goes in the modernization PR's body.

### When nothing in the folder shipped

The folder stays unconverted: leave it as it is, named with `--pending` in every check, until the maintainer rules where its originals are preserved. There is no feature spec to derive and no bundle to archive into, because a feature bundle exists only from its first ratified change ([feature-bundles.md](feature-bundles.md#feature-bundle-layout)), so step 1's archive and step 4's `x-amends` and archive links have nothing to point at.

- Nothing retires or rewrites its originals: they are kept byte for byte, like every folder's.
- Once the maintainer has ruled, the folder's requirements go through shaping as the feature's first change ([change-shaping.md](change-shaping.md#naming)): a shaping document with no `x-amends`, and deltas with no existing spec as their base, each writing its facet spec from a `DOCUMENT` entry ([changes-and-deltas.md](changes-and-deltas.md#deltas)).
- Until then the whole-bundle check cannot pass, so the PR body lists the folder as an open decision.

## The seven steps

### 1. Archive the originals

The original PRD and TRD move byte for byte to `features/{feature}/changes/archive/YYYY-MM-DD-initial/`, where they serve as the feature's first change. Move them with `git mv` and change nothing in them: their status fields, changelog tables and wording stay as written, as the record of what was approved under 0.1.0.

The date is the original documents' created date. Take it from the first of these that exists:

1. The PRD's `**Created:**` header, which 0.1.0 did not require.
2. The changelog's initial row, the one that records the initial version.
3. The commit that created the PRD: `git log --diff-filter=A --follow --format=%as -- docs/product/features/{feature}/PRD.md | tail -1`.

The originals get no OKF front matter. The profile checks skip these two files, and no others there, once the feature log's Modernized entry (step 5) links the archive ([okf-profile.md](okf-profile.md#archived-originals) has the full conditions). The archive's generated `index.md` lists them as archived originals.

Confirm each archived file is unchanged by comparing it with the original at the modernization PR's base: `git show <base>:docs/product/features/{feature}/PRD.md | cmp - <archived PRD>`.

### 2. Derive the feature spec from what shipped

Write the spec overview and facet specs from the code and the original documents, covering shipped behavior only. The code says what shipped; the original documents give the intent, the words and the IDs. Use the templates in `templates/documents/` and write in durable tense ([feature-bundles.md](feature-bundles.md#durable-tense)). The overview is complete from the start, not metadata-only, because its behavior has shipped. Start `log.md` from `templates/documents/feature-log.md.tmpl`.

Each spec unit gets a stable ID. Keep the original document's ID for each requirement you carry into the spec, so `FR-1` in the archived PRD is `FR-1` in the facet spec. A unit with no original ID takes the next free number for its prefix, checked against the archived originals too: an ID they use is never reused ([feature-bundles.md](feature-bundles.md#spec-units)).

Stories and scenarios move to the feature root with what shipped, and no more. A story gains front matter (`type: story`, `status: stable`) and loses its 0.1.0 `**Status:**` line. Each mismatch ruling applies to stories and scenarios as it does to the spec unit (step 3), so no story or scenario at the feature root asserts behavior that never shipped, such as a lead time the code doesn't use.

What shipped of a story or scenario file decides where it goes. A file that shipped only in part is split, as canonization splits one ([changes-and-deltas.md](changes-and-deltas.md#reconciling-at-canonization)):

| What shipped of the file | The feature root gets | The change in step 4 gets |
|--------------------------|-----------------------|---------------------------|
| All of it, and it agrees with the code | The file unchanged, apart from a story's front matter and status line | Nothing |
| Part of it | The shipped scenarios, or the story with its shipped acceptance criteria | The file at the same path, with the deferred scenarios or deferred acceptance criteria added back |
| Nothing | Nothing | The whole file |

Surface-specific scenarios keep their app path, `apps/{surface}/docs/features/{feature}/scenarios/`. The rulings apply to them too, and deferred scenarios leave the file, which keeps only what shipped. The change in step 4 accounts for each such file:

- Its delta lists the file under `## App-local scenario files`, with the file as the modernization PR leaves it as base text ([changes-and-deltas.md](changes-and-deltas.md#app-local-scenario-files)).
- Its shaping document quotes the deferred scenarios, so its promotion PR writes them back.

Behavior in the code that no original document describes is not part of this conversion: code alone never admits a spec, so it enters through `shaping/` or `ideas/` (`SKILL.md`, Stages).

### 3. Rule on each mismatch

Wherever the spec and the code disagree, the maintainer decides which is right. Present each mismatch with what the original document says, what the code does, and the evidence for each. A ruling covers every statement of the behavior: the spec unit, and every story and scenario that asserts it.

- **The code is right:** the feature spec, stories and scenarios state what the code does.
- **The document is right:** the code never shipped the intended behavior. The feature spec, stories and scenarios still state what shipped, and the intended behavior is unbuilt work: step 4 carries it as a modification of that spec unit and of each story and scenario file that asserts it.

Each ruling becomes a feature-log entry, a Decision entry with the mismatch, the ruling, its reason and who ruled. A consequential one also becomes an ADR: a decision that is hard to reverse, surprising and the result of a real trade-off ([tech-decisions.md](tech-decisions.md)). ADRs live outside `docs/product/`, and the log entry links the ADR.

### 4. Carry the unbuilt work forward

Requirements that never shipped become one change in `shaping/`, with deltas against the new spec: `shaping/{feature}--{change}/`, named for what the change delivers. Its shaping document carries `x-amends: {feature}`, quotes each carried-forward requirement as written, links the archived originals and holds the provenance record ([change-shaping.md](change-shaping.md#provenance)).

The change's delta lists everything it carries, as the delta contract requires ([changes-and-deltas.md](changes-and-deltas.md#format)):

| Carried forward | Delta entry |
|-----------------|-------------|
| A requirement that never shipped and has no shipped spec unit to modify | `ADDED`, with the next free ID, as canonization does for a deferred addition ([canonization.md](canonization.md#1-coverage-check)). The original ID stays in the archive as provenance. |
| A spec unit for which the maintainer ruled that the document was right | `MODIFIED`, with the shipped unit as base text |
| A story or platform-level scenario file split in step 2, or revised by a ruling that the document was right | `MODIFIED`, with the feature-root file as base text |
| A story or platform-level scenario file that is not at the feature root | `ADDED` |

Each story and platform-level scenario file sits in the change's `stories/` or `scenarios/` at its feature-root path. Once the change ships, canonization applies each file's reconciled entry ([changes-and-deltas.md](changes-and-deltas.md#reconciling-at-canonization)).

Approval under 0.1.0 doesn't carry over: the change reaches `features/{feature}/changes/` only through its own promotion PR, after its PRD, TRD, stories and scenarios are drafted and approved like any other change. A 0.1.0 PRD still marked as a draft, never approved, is handled the same way.

Live open questions in the original documents move to the shaping document they now concern, or to the register, `docs/product/open-questions.md` ([open-questions.md](open-questions.md)), with a blocking level and a resolution method. Each takes the next number in its new home and names the original it came from.

Rebase every inbound link to a moved question, such as a story's `../PRD.md#oq-1`, to the question's new home. Then regenerate the open-questions index, with the same `--pending` as the profile check:

```bash
python3 "<skill-dir>/scripts/open-questions.py" index --pending {unconverted} docs/product
```

Don't edit the archived originals to fix a question link that breaks once they are archived, such as a relative link to a question in another folder. `open-questions.py` doesn't follow the question links inside them, so a broken one never fails a check ([open-questions.md](open-questions.md#history)). A live document's link into the archive is checked like any other.

### 5. Convert the history

Changelog rows become `log.md` entries, one entry for each row of each changelog table, under the row's date. The feature log runs oldest first, while 0.1.0 changelogs ran newest first, so reverse the order. Each entry names the row's change, the document whose changelog held it, linked in the archive, and its rationale as the reason; leave the reason out when the rationale was blank or a dash:

```markdown
## 2026-05-11

- **Recorded in 0.1.0:** Added FR-3: no reminders for declined events
  - Document: PRD changelog, [archived](changes/archive/2026-04-20-initial/PRD.md)
  - Reason: Members who declined an event were still reminded, and some turned reminders off altogether.
```

Decision-ledger files become ADRs, for consequential decisions, or feature-log entries, for the rest. Each ledger then retires under step 7.

Market and positioning details go to research notes in `docs/product/research/`, as [product-vision.md](product-vision.md#market-context-research-note) describes: segments, competitors, survey results, positioning claims. Name each note for when its evidence was gathered and record in it where the detail came from. The archived originals keep the detail as written; the feature spec and the shaping document don't repeat it.

Finish the log with a Modernized entry, dated the day of the modernization PR. Put each mismatch ruling's Decision entry under the same date, before it. The Modernized entry records:

- the move to the archive, linking it;
- what the feature spec covers;
- the change that carries the unbuilt work;
- where each live open question moved;
- the research notes written;
- each retired artifact, with where its content went and the maintainer's approval;
- the modernization PR.

### 6. Move plans out

Committed implementation plans leave the repository. Anything durable in them goes to the feature spec, an ADR or the log first: a decision and its reason, a finding that explains shipped behavior, or why a requirement waits. Task lists, file lists and step-by-step instructions are not durable; Git history keeps them.

Design documents under `docs/plans/` go the same way, their durable content to the shaping document, an ADR or the log. From here on, execution plans stay out of Git (`SKILL.md`, Implementation Boundary).

### 7. Retire artifacts with approval

Apply the [artifact retirement rules](artifact-retirement.md) for maintainer approval and where the artifact’s content must land first.

Retiring an artifact deletes it in the modernization PR; Git keeps its content. List each retirement in the PR body for the maintainer to approve, and record it in the Modernized entry. The archived originals are not retired: they are the feature's first change.

Engineering references found along the way, such as architecture contracts, vendor notes and implementation notes, stay outside `docs/product/`. Move them to the project's engineering documentation if they sit inside it; a spec or TRD links them as external links.

## Finishing the modernization PR

Regenerate the indexes and check the conversion from the project root: the profile check, the pinned upstream validator, downloaded as [okf-profile.md](okf-profile.md#checks) shows, and the open-questions check ([open-questions.md](open-questions.md)):

```bash
python3 "<skill-dir>/scripts/okf-profile.py" index --pending {unconverted} docs/product
python3 "<skill-dir>/scripts/okf-profile.py" check --pending {unconverted} docs/product
python3 /tmp/okf-validate.py docs/product
python3 "<skill-dir>/scripts/open-questions.py" check --pending {unconverted} docs/product
```

While any folder remains unconverted, don't run the profile check or the open-questions check without `--pending`: both fail on it. Index generation writes no `index.md` into such a folder, which is left byte for byte as it was; the index of `features/` still lists it. The validator passes with unconverted folders: it only warns that a file without front matter is not a concept.

After the last conversion, run the whole-bundle commands, with nothing left pending: index generation, the profile check and the open-questions check without `--pending`, and the validator again. From then on CI runs the checks on the whole bundle.

```bash
python3 "<skill-dir>/scripts/okf-profile.py" index docs/product
python3 "<skill-dir>/scripts/okf-profile.py" check docs/product
python3 /tmp/okf-validate.py docs/product
python3 "<skill-dir>/scripts/open-questions.py" check docs/product
```

Before asking the maintainer to merge, confirm:

- the original PRD and TRD sit in the archive, byte-identical;
- the feature spec covers only shipped behavior, and each story and scenario at the feature root states only what shipped, with the rulings applied;
- each requirement that never shipped is in the change in `shaping/`, and each story and scenario file it carries is listed in its delta;
- each live open question has moved, and every link to it resolves;
- each market detail is in a research note;
- the log carries every changelog row and every mismatch ruling;
- no plan remains;
- every concept's OKF `type` and `status` match its path, and the profile and open-questions checks pass with the remaining 0.1.0 folders pending, or the whole-bundle checks after the last conversion.

The PR body holds the accounting, each mismatch with the maintainer's ruling, and each retirement with the maintainer's approval.

When the project tracks changes on a board, the change carried forward gets an item in Shaping after the modernization PR merges, which puts its shaping directory on the default branch, and only once the maintainer approves the board write ([board-mapping.md](board-mapping.md#board-moves); `SKILL.md`, GitHub Writes).

For an optional example, see [a folder with shipped and unbuilt work](modernization-example.md).
