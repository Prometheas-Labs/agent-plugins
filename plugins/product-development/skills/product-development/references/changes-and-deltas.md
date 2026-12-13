# Changes and Deltas

Load this reference when writing, reviewing or applying deltas. [Change shaping](change-shaping.md) defines a change's identity, provenance and lifecycle. For promotion's overlap check and canonization's base check, also load [delta-checks.md](delta-checks.md). Terms follow the skill's glossary, [CONTEXT.md](../CONTEXT.md).

## When to stop

The agent doing the work makes the checks in this contract and in [Delta Checks](delta-checks.md). Where a rule says **stop**, apply nothing and go on only once the problem is fixed. Take it to the maintainer when the rule says so, when it doesn't say how to fix the problem, or when a [stop condition](../SKILL.md#stop-conditions) applies.

## Deltas

A delta lists the spec units a change adds, modifies or removes in one feature spec document. Write one delta per document the change touches:

| Delta file | Target |
|------------|--------|
| `deltas/{facet}.delta.md` | The facet spec `{facet}.md` |
| `deltas/{feature}-spec.delta.md` | The feature overview |
| `deltas/{feature-id}/{facet}.delta.md` | `features/{feature-id}/{facet}.md`, a document in another feature |

Never write a delta for a reserved `index.md` or `log.md`. If canonization finds an `index.delta.md` or `log.delta.md`, qualified or not, stop.

**A change to the overview outside its units**, such as completing a metadata-only overview or adding a Facets row for a new facet, rewrites the whole document with a `DOCUMENT` entry that holds `Base text:` and `New text:`.

**A delta that writes a new facet spec** targets a document that does not exist yet. Open it with a `DOCUMENT` entry whose `Text:` holds the facet's front matter (`type`, `title`, `description`, `status`, `tags`), title and summary. Canonization writes the facet from that entry and the delta's added units. If a delta has units for a missing document and no `DOCUMENT` entry, stop.

**A delta against another feature** always uses the feature-qualified path, as in a merge or split. The qualifier is what tells another feature's `sharing.md` from the change's own.

- Its heading is `# Delta: {feature-id}/{facet}.md`.
- Its whole-file unit paths are relative to that feature's root.
- A story or scenario file it adds sits in the change under `{feature-id}/stories/` or `{feature-id}/scenarios/`.
- Checks and reports name a unit in another feature with its feature, such as `calendar-links/FR-01`, and a change in another feature the same way, such as `calendar-links/link-expiry`.

List each story and platform-level scenario file the change adds or revises in the delta of the facet whose behavior it covers. Template: `templates/documents/delta.md.tmpl`.

### Format

A delta has up to five sections. `DOCUMENT` comes first and `App-local scenario files` last. Leave out the ones it doesn't need.

| Section | Entries | Each entry holds |
|---------|---------|------------------|
| `## DOCUMENT` | None; the section is the entry | To write a document: `Text:` with its front matter, title and summary. To rewrite one: `Base text:` and `New text:`, each with the whole document. A rewrite holds no other entries. |
| `## ADDED` | One `###` per unit | `Section:` the heading the unit joins, then `Text:` and the unit |
| `## MODIFIED` | One `###` per unit | `Base text:` and the unit as it stood when the delta was written, then `New text:` and the unit as the change leaves it |
| `## REMOVED` | One `###` per unit | `Base text:` and the unit as it stood when the delta was written |
| `## App-local scenario files` | One `###` per file | See [App-local scenario files](#app-local-scenario-files) |

Under `ADDED`, `MODIFIED` and `REMOVED`, an entry's heading is the unit's ID, or a whole-file unit's path relative to the feature root.

**Whole-file units** hold less, because the file in the change's `stories/` or `scenarios/` is the new text. An `ADDED` file's entry is only its heading. A `MODIFIED` file's entry holds only `Base text:`, as a `REMOVED` one does. At canonization a reconciled entry may carry the file's text as well ([Reconciling at canonization](#reconciling-at-canonization)).

**Unit text** sits in a fenced block, `~~~markdown`, or `~~~gherkin` for a scenario file. Write it exactly as it reads, or will read, in the feature spec, heading included.

**Fences** follow CommonMark. The outer fence is a run of three or more tildes or backticks, and the payload ends at the first line that holds only a run of the same character at least as long. Make the outer fence longer than every fence inside the unit: wrap a unit that contains `~~~` in `~~~~markdown` and `~~~~`. A line of text after a payload's closing fence means an inner fence closed it early. Stop and lengthen the outer fence.

**`Section:`** names a heading in the target document:

| The anchor | Result |
|------------|--------|
| Matches one heading | The unit joins that section |
| Is a plain title that matches no heading | The unit starts a new `##` section at the end of the document |
| Matches more than one heading, such as `Requirements` under both `Members` and `Guests` | Stop at the base check and apply nothing. Give the heading path instead: `Section: Guests > Requirements`. |
| Is a heading path that matches no heading | Stop at the base check and apply nothing |

An example:

```markdown
---
type: delta
title: Invitations delta for invite-expiry
description: Spec units the invite-expiry change adds and modifies in the invitations facet.
status: stable
---

# Delta: invitations.md

## ADDED

### FR-12

Section: Requirements

Text:

~~~markdown
### FR-12 Invitation expiry

An invitation that has no response 14 days after it was sent expires. The organizer is told when an invitation expires.
~~~

### scenarios/invitation-expiry.feature

### stories/US-007-invitation-expiry.md

## MODIFIED

### FR-03

Base text:

~~~markdown
### FR-03 Invitation responses

An invitee can accept or decline an invitation. An accepted invitation adds the event to the invitee's calendar.
~~~

New text:

~~~markdown
### FR-03 Invitation responses

An invitee can accept or decline an invitation. An accepted invitation adds the event to the invitee's calendar. An expired invitation cannot be accepted.
~~~
```

Rules:

- **Name every unit the change touches.** Canonization does not change a unit that is missing from the deltas.
- **Copy base text** from the current feature spec when you write the delta, without editing it. The base check compares against it.
- **Number a new unit** with the next free number for its prefix ([feature-bundles.md](feature-bundles.md#spec-units)). The PRD uses the same IDs for the requirements it adds or revises, so each PRD requirement traces to the unit it becomes.
- **Write `Text:` and `New text:` in durable tense.** Words such as "will", "now", "no longer" or "new" would land in the feature spec.
- **Give every story and platform-level scenario file the change adds or revises its own whole-file entry:** `ADDED` for a file new to the feature root, `MODIFIED` for a revised one. The overlap and base checks cover these entries, and canonization moves only the files the reconciled deltas list. A change that holds a file its deltas don't list cannot be canonized. App-local scenario files are listed [separately](#app-local-scenario-files).

### Moving a unit

To move a unit to another facet or another feature, write two entries: a `REMOVED` entry, with base text, in the delta of the document it leaves, and an `ADDED` entry in the delta of the document it joins.

- **Between facets of one feature**, the unit keeps its ID. The base check accepts an `ADDED` ID that the same change removes from the same feature.
- **Into another feature**, the unit keeps its ID if the receiving feature has not used it in its feature spec, its change archive or its changes in flight. Otherwise it takes the next free ID there, the PRD maps the old ID to the new one, and the lineage-log entry records the mapping.

The overlap check reads the pair as the change's own move. It reports the unit only when another change touches it too, and then says the change `moves` it.

### App-local scenario files

Surface-specific scenarios stay with their app, in `apps/{surface}/docs/features/{feature}/scenarios/`. Write them before promotion. The promotion PR edits them in place, so canonization does not move them, and they are not whole-file units.

**List each file** the change adds or changes in the relevant delta, under `## App-local scenario files`. Head its `###` entry with its path from the repository root.

| File | The entry holds |
|------|-----------------|
| Revised | `Base text:` with the file as it stood before the change |
| Added | Nothing more |

The overlap check compares these paths too.

**Keep the base text current until the merge.** When the promotion PR merges, the recorded base text must equal the file as it stood immediately before. That is the file at the merge commit's first parent, `git show <merge-sha>^1:<path>`, where an added file must be absent. If another change revises the file after you record its base text, rebase the base text in the promotion PR before it merges.

**Read a promoted scenario at the merge commit**, `git show <merge-sha>:<path>`. A later change may already be editing the working copy.

**At canonization**, account for each file as for the change's other scenario files:

| Outcome | Entry in the reconciled delta | The file |
|---------|-------------------------------|----------|
| Shipped | Kept as listed | Stays as the promotion PR left it |
| Deferred | Dropped | The canonization PR restores it from the recorded base text, or deletes it if the change added it |
| Partly shipped | Carries `New text:` with the base text plus the shipped scenarios | The canonization PR writes that text |

The shaping item a deferral creates starts from the file at the promotion PR's merge commit.

**Check before you restore, delete or rewrite a file.** If a check fails at canonization, stop, and the maintainer reconciles the file.

1. For every such file: it still reads as it did at the merge commit, `git show <merge-sha>:<path>`. If it doesn't, another change has edited it since.
2. For a deferral, or a dropped Ratified change: the recorded base text equals the file at the merge commit's first parent, and a file you would delete is absent there. Otherwise the base is stale, and putting it back would undo another change's revision.

**Dropping a Ratified change** undoes its app-local edits in the drop PR, since the promotion PR made them on the default branch. For each file the ratified deltas list:

1. Run both checks above.
2. If they pass, restore a revised file from its recorded base text, or delete a file the change added.
3. If one fails, don't restore or delete that file. The maintainer reconciles it. When another change has edited it since, that means removing only the dropped change's edits and keeping the later ones.

A change dropped before its promotion PR merged made no app-local edits on the default branch.

## A change's stories and scenarios

A change carries its own stories and scenarios until it is canonized. The feature root keeps only those of shipped behavior, so anyone reading `scenarios/` there reads only what the product does.

For example, the `shared-calendars` feature root has one story and one scenario file. The change `invite-expiry` adds a story and a scenario file. The change `decline-with-note` adds a story and revises the existing scenario file:

```
features/shared-calendars/
  stories/US-001-respond-to-invitation.md        shipped
  scenarios/invitation-responses.feature         shipped
  changes/invite-expiry/
    stories/US-007-invitation-expiry.md          added by the change
    scenarios/invitation-expiry.feature          added by the change
  changes/decline-with-note/
    stories/US-008-decline-with-note.md          added by the change
    scenarios/invitation-responses.feature       the change's revised version
```

`decline-with-note`'s delta lists `scenarios/invitation-responses.feature` under `MODIFIED`, with the shipped file as its base text. The shipped version stays at the feature root until canonization, when the revised file replaces it and the added story moves there. The archived change keeps its PRD, TRD and deltas, and any story or scenario file that did not move.

### Reconciling at canonization

Canonization accounts for each story and platform-level scenario file, as it does for each requirement, and writes the outcome into the reconciled deltas ([canonization.md](canonization.md#1-coverage-check)). "Carries text" below means `Text:` for an added file and `New text:` for a revised one.

| Outcome | Entry in the reconciled delta | At the feature root | The change's own file |
|---------|-------------------------------|---------------------|-----------------------|
| Shipped | Kept as listed | The change's file | Moves to the feature root |
| Changed | Carries the approved file as text | Written from that text | Stays in the archived change |
| Rebased | `Base text:` is the file as it now stands at the feature root; `New text:` is the change's revision applied on top of it | Written from `New text:` | Stays in the archived change |
| Partly shipped | Carries only the shipped scenarios as text | Written from that text | Stays in the archived change, for the shaping item |
| Deferred | Dropped | Unchanged | Stays in the archived change; the shaping item starts from a copy |

- **A platform-level scenario file is one whole-file unit**, whatever its scenarios' outcomes. If every scenario in it is deferred, the file is deferred. If only some are, it is partly shipped.
- **Never move the change's own file when its entry carries text.** That would publish the expectation that did not ship.
- **Rebase** a revised file that fails the base check because its feature-root version drifted, usually when another change canonized an edit to it. The maintainer confirms any change in meaning.
- **Split a story the same way** when only some of its acceptance criteria shipped.
- **A split file that also changed or was rebased** carries a single text with all of it.
- **App-local scenario files** follow [their own table](#app-local-scenario-files).

**`DOCUMENT` entries** are reconciled like a changed unit, with the maintainer's approval:

1. Rewrite any description, summary or Facets row that describes deferred behavior, so it describes only what shipped.
2. Remove links to deferred facet specs, stories and scenarios.
3. If every unit of a new facet spec is deferred, don't write the facet. Leave its delta out of the reconciled deltas; it stays in the archived change.
4. Resolve every relative link in the text against the bundle as it will be after canonization. Include `./` forms and the target of each reference-style link definition. If a link does not resolve, stop.

A link to an existing document the change leaves alone resolves. A link to a deferred facet spec, story or scenario does not, nor does one to a file the change removes or to an app-local scenario file the deferral deletes. The first-version fixture, `tests/fixtures/first-version/`, defers a whole facet this way.

## Shipping and canonization

A ratified change stays in `changes/{change}/` until it ships and is canonized. [canonization.md](canonization.md) owns both: the ship signal, the Shipped entry, and the steps that account for the change, apply its deltas and archive it. Apply no delta to the feature spec outside that workflow.
