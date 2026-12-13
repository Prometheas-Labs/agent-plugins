# Repository guidance

## Local validation

Before handing off a change, run `git diff --check <base>` using your branch's
merge base with its target branch. Include new files in the diff. Run the
checks that cover the changed files from the repository root. Use the pinned
Nix commands in [Running Tests](docs/development.md#running-tests).

- **Marketplace manifests or plugin registration.** Run
  `tests/marketplace-package.bats` and the affected plugin's package suite if
  it has one. Include moved or renamed paths referenced by a manifest.
- **Plugin code, resources, tests, or fixtures.** Run the affected plugin's
  suites. For Product Development, include its package suite for packaging
  changes and the relevant skill suites for changed scripts, templates, or
  fixtures. For Branch Guard, run the `plugins/branch-guard/tests` directory.
- **Root Markdown, `docs/`, or Product Development docs and templates.** Run
  `lint-docs.py`. If you change the linter, its dependencies, or its tests,
  also run `plugins/product-development/tests/lint-docs.bats`.
- **CI workflow, command-list script, or documented test commands.** Run the
  [CI command-list check](docs/development.md#continuous-integration) and any
  suite whose invocation changed.
- **Shared tooling such as `flake.nix` or `flake.lock`.** Run the full suite
  list, the docs linter, and the CI command-list check. Use the same full run
  when you cannot narrow the impact to particular suites.

Report which checks ran and their results. For optional Git hook automation,
use the same commands in a local `pre-push` hook that validates the revision
being pushed and preserves existing hook behavior.
