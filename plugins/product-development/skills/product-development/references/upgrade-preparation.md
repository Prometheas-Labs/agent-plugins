# Prepare a 0.1.0 Upgrade

Load this reference before converting the first 0.1.0 feature folder or when retrofitting a project with files installed or written with 0.1.0.

- **Set up the bundle.** If `docs/product/` lacks the 0.2.0 scaffold, run `"<skill-dir>/scripts/init.sh" .` from the project root; it never overwrites.
- **Prepare the foundation documents.** The constitution and vision gain front matter as [okf-profile.md](okf-profile.md#front-matter) describes; a 0.1.0 vision is split as [product-vision.md](product-vision.md#splitting-an-existing-vision) describes, in its own PR.
- **Reconcile `docs/product/AGENTS.md` and `docs/product/README.md`.** 0.1.0 installed both, so `scripts/init.sh` skips them, and it never overwrites them: their 0.1.0 instructions still send a new PRD to the feature folder and say to edit PRDs and TRDs in place with a changelog. Rewrite each from the current template, `templates/AGENTS.md.tmpl` and `templates/README.md.tmpl`, keeping the project's own guidance, such as conventions or notes added after setup. For modernization, do this in the first modernization PR or a separate PR before it. For a mixed retrofit, reconcile them before seeding, in the retrofit PR or a separate PR before it.

For a mixed retrofit, prepare any 0.1.0 constitution and vision before the retrofit PR's profile check. Their missing front matter fails the check. Regenerate the indexes after adding front matter, since it moves both documents into the root index.

Use one `--pending` for each folder still in the 0.1.0 layout when running scoped index and check commands. See the [OKF profile](okf-profile.md#checks) and [pending question tables](open-question-conversion.md). After the last conversion, run the whole-bundle checks.
