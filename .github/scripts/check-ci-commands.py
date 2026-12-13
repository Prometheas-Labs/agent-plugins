"""Check that the documented Nix commands match the CI matrix."""

from collections import Counter
from pathlib import Path

import yaml


root = Path(__file__).resolve().parents[2]
docs = (root / "docs/development.md").read_text(encoding="utf-8")
section = docs.partition("\n## Running Tests\n")[2]
intro, opening_fence, block = section.partition("\n```bash\n")
block, closing_fence, _ = block.partition("\n```\n")
if not (opening_fence and closing_fence) or any(
    line.startswith("## ") for line in intro.splitlines()
):
    raise SystemExit("Expected a bash command block under Running Tests in docs/development.md")

prefix = "nix develop -c "
lines = (line.strip() for line in block.splitlines())
documented = Counter(line.removeprefix(prefix) for line in lines if line.startswith(prefix))
workflow = yaml.safe_load((root / ".github/workflows/tests.yml").read_text(encoding="utf-8"))
scheduled = Counter(workflow["jobs"]["suites"]["strategy"]["matrix"]["command"])

missing = sorted(documented - scheduled)
undocumented = sorted(scheduled - documented)
if missing or undocumented:
    for command in missing:
        print(f"Missing from CI: {prefix}{command}")
    for command in undocumented:
        print(f"Missing from docs: {prefix}{command}")
    raise SystemExit(1)
