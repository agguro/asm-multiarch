"""Compare the source ledger and catalog to the preserved migration baseline."""
import csv
from pathlib import Path
import re
import subprocess
import sys

from style import issues

root = Path(__file__).resolve().parents[1]
repo = root.parent
errors = []


def rows(name):
    with (root / name).open() as stream:
        yield from csv.DictReader(stream, delimiter="\t")


mapped = {row["input"] for row in rows("sources.tsv")}
assembly = {row["path"] for row in rows("baseline.tsv")
            if row["path"].endswith((".s", ".asm"))}
for name in sorted(assembly - mapped):
    errors.append(f"{name} missing from source map")
catalog = (root / "CATALOG.md").read_text()
for name in re.findall(r"\]\(([^)#]+)", catalog):
    if not (root / name).exists():
        errors.append(f"broken catalog link {name}")
with (root / "tools/tests.tsv").open() as stream:
    directories = [row[0] for row in csv.reader(stream, delimiter="\t")]
if len(directories) != len(set(directories)):
    errors.append("duplicate test directory")
for name in directories:
    if name + "/" not in catalog or not (root / name / "README.md").is_file():
        errors.append(f"{name} missing documentation or catalog entry")


def paths(*args):
    data = subprocess.check_output(["git", *args, "-z", "--", "x86_64"], cwd=repo)
    return {repo / item.decode() for item in data.split(b"\0") if item}


files = paths("diff", "--name-only", "--diff-filter=ACMRT", "9ed3809f0")
files |= paths("ls-files", "--others", "--exclude-standard")
sources = sorted(f for f in files if f.suffix in (".s", ".inc", ".ld"))
for path in sources:
    for line, detail in issues(path.resolve()):
        errors.append(f"{path.relative_to(root)}:{line}: {detail}")
if errors:
    sys.exit("\n".join(errors))
print(f"{len(assembly)} baseline assembly paths mapped, {len(directories)} catalog "
      f"destinations, {len(sources)} maintained files passed mechanical style checks")
