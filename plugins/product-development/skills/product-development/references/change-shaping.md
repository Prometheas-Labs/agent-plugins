# Change Shaping

Load this reference to classify and name work, record its provenance, promote its documents or revise a ratified change. The [delta contract](changes-and-deltas.md) defines how a change accounts for spec units. Terms follow the skill's glossary, [CONTEXT.md](../CONTEXT.md).

## What a change is

A change is one bounded addition to or revision of a feature, including the feature's first version. Every PRD and TRD describes a change:

- The **PRD** says what the change does and why.
- The **TRD** says how the change will be built.
- The **deltas** list the spec units the change adds, modifies or removes in the feature spec.
- The change's own **stories** and **scenarios** describe the behavior it adds or revises.

A change record is dated history. It describes work that has not shipped when it is written, so planning tense is correct in its PRD and TRD. Delta text is the exception: canonization applies it to the feature spec word for word, so write it in the feature spec's [durable tense](feature-bundles.md#durable-tense).

### Classifying the work

Classify what discovery found before you shape it. Each class is a change, or a lineage event carried by a change:

| Classification | Path |
|----------------|------|
| Independent new feature | A change in `shaping/` that creates a new feature bundle when ratified |
| Incremental amendment | A small change, with deltas against the existing feature spec |
| Evolution or migration | A change in `shaping/` whose shaping document names its target feature with `x-amends: {feature}`. The ratified feature spec stays in force while the change is worked out. |
| Fundamental change | A change whose deltas replace most of the feature's spec units, or a lineage event (split, merge or drop) recorded in the lineage log `features/log.md` |

Work that evolves a feature is a change to that feature's bundle, so the feature keeps one lineage. Never create a competing feature directory for it. The maintainer decides, through the promotion PR, whether to create a new feature beside an existing one or to split one.

A fundamental change is the right class when the work:

- replaces the underlying technology, such as one analytics vendor with another;
- fundamentally changes the privacy or consent model;
- rearchitects the feature so far that most of its spec units would be rewritten;
- splits one feature into several, or merges several into one.

This is a judgment. If the volume of changes would confuse someone who reads the deltas against the current feature spec, treat the work as a fundamental change and say so in the PRD.

### Provenance

The shaping document records why the change is being made and on what evidence. The PRD carries that record forward, so the reasons outlive canonization. Fill in every row, and write "none" rather than leave one out.

| Record | What it holds |
|--------|---------------|
| Current artifacts | The feature spec units, contracts and package or API surfaces the change touches, and the implementation constraints it works within |
| Affected consumers | Upstream and downstream owners, surfaces and integrations the change affects, and the follow-up each one needs |
| Compatibility constraints | Public, package, API and data compatibility the change must keep, its migration effect, and who owns any migration work |
| Decisions | Each stakeholder decision: who decided what, and when, the reason, and the assumptions still unresolved |
| Evidence | Internal evidence (issues, reviews, tests, incidents, consumer requirements) and external sources, each with a direct link and the claim each source supports |
| Rejected alternatives | Each alternative considered and why it lost, including keeping the current boundary and creating an independent feature |
| Non-goals and boundaries | For the active delivery team: the scope, refactors and adjacent clean-up the change excludes, and the boundaries its implementation must not cross |

Discovery is not approval. The record informs the maintainer, who decides in the promotion PR.

## Change states

A change's state comes from its path, plus two recorded signals:

| State | Where the change sits | Signal | OKF `status` |
|-------|----------------------|--------|--------------|
| Idea | `ideas/` | — | `draft` |
| Shaping | `shaping/{feature}--{change}/` | — | `draft` |
| In review | `shaping/{feature}--{change}/` | Its promotion PR is open | `draft` |
| Ratified | `features/{feature}/changes/{change}/` | Its promotion PR merged | `stable` |
| Shipped | `features/{feature}/changes/{change}/` | A feature-log entry records the ship signal | `stable` |
| Canonized | `features/{feature}/changes/archive/YYYY-MM-DD-{change}/` | — | `deprecated` |
| Dropped | Deleted | A lineage-log entry records the drop and its reason | — |

- **Ratified or Shipped?** They share a path. Read the feature log: a Shipped change has a Shipped entry.
- **In review?** Read it from the forge, not the tree.
- **A Shipped change cannot be dropped.** Its behavior is live. To withdraw it, shape a new change whose deltas remove that behavior, and canonize that change like any other.

## Naming

- `{change}` is lowercase kebab-case and names what the change does: `invite-expiry`, `decline-with-note`. Name a feature's first version for what it delivers, too.
- `archive` is reserved, because `features/{feature}/changes/archive/` holds the change archive. If a change has that name, stop the promotion ([ratification.md](ratification.md#1-prepare-the-promotion-pr)).
- A change name is unique within its feature, including the change archive. Two features may each have a change of the same name, so a change is identified as `{feature}/{change}`, such as `calendar-links/link-expiry`. Use that form in every check, report and log that spans more than one feature.
- While shaped, a change lives in `shaping/{feature}--{change}/`, where `{feature}` is the feature it creates or amends. Use one directory per change, never more than one change in a directory.
- A change to an existing feature names it in its shaping document's front matter, `x-amends: {feature}`. A change that creates a feature has no `x-amends`.

## Change directory

```
shaping/{feature}--{change}/           while shaped and in review
  {change}.md                          shaping document (type: shaping)
  PRD.md                               type: prd
  TRD.md                               type: trd
  deltas/{facet}.delta.md              type: delta
  deltas/{feature-id}/{facet}.delta.md type: delta, against another feature
  stories/US-<NNN>-<short-name>.md     type: story
  scenarios/*.feature
  {feature-id}/stories/, {feature-id}/scenarios/
                                       files the change adds to another feature

features/{feature}/changes/{change}/   once ratified, until canonized
  (the same files)
```

The promotion PR:

1. Moves the PRD, TRD, deltas, stories and scenarios from the shaping directory to `features/{feature}/changes/{change}/`.
2. Moves the shaping document with them, or absorbs it into the PRD. The PRD keeps the provenance record either way.
3. Sets the moved documents' `status` to `stable`.
4. Adds a Ratified entry to the feature log in the [log format](feature-bundles.md#feature-log).
5. Deletes the shaping directory.
6. For a new feature, also creates the feature bundle: a metadata-only feature overview that claims no behavior ([layout](feature-bundles.md#feature-bundle-layout)), `log.md` and `changes/`. A split into a new feature initializes the receiving bundle the same way ([feature-bundles.md](feature-bundles.md#no-stub-bundles)).

## Changing a ratified change

A ratified change records an approval, so a change in its meaning needs one too:

1. Draft the revision in `shaping/{feature}--{change}/`.
2. With the maintainer's approval, open a promotion PR for it.
3. Its destination, `changes/{change}/`, already exists, so stop the promotion. The maintainer decides how the revision lands.

Edits that don't change meaning (typos, links, clarifications) may go in directly.
