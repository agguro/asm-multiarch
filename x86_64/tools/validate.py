"""Run reviewed local make targets for maintained destinations only."""
import argparse
import csv
import os
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("action", choices=["clean", "all", "check", "test", "rebuild"])
parser.add_argument("--tui", action="store_true", help="only maintained terminal examples")
parser.add_argument("--mode", choices=["release", "debug"])
parser.add_argument("--only", nargs="+", help="retry listed manifest directories only")
parser.add_argument("--start", help="resume at a manifest directory")
parser.add_argument("--jobs", type=int, default=4)
args = parser.parse_args()
if args.jobs < 1:
    parser.error("jobs must be positive")

with (root / "tools/tests.tsv").open() as stream:
    plan = dict(csv.reader(stream, delimiter="\t"))
mapped = set()
with (root / "sources.tsv").open() as stream:
    for row in csv.DictReader(stream, delimiter="\t"):
        if row["baseline_group"].startswith("excluded/"):
            continue
        for name in row["destination"].split(";"):
            target = (root / name).resolve()
            if not target.is_dir():
                target = target.parent
            if root not in target.parents or not (target / "Makefile").is_file():
                sys.exit(f"Invalid build directory {target}")
            mapped.add(str(target.relative_to(root)))
if mapped != plan.keys():
    sys.exit(f"Unmatched build directories {sorted(mapped ^ plan.keys())}")
names = [name for name in plan if not args.tui or name.startswith("examples/tui/")]
# Start an independent local jobserver for each directory. Do not pass an
# outer make invocation's jobserver descriptors or command-line overrides.
env = os.environ.copy()
for key in ("MAKEFLAGS", "MAKEOVERRIDES", "MFLAGS"):
    env.pop(key, None)
if args.only:
    unknown = set(args.only) - set(names)
    if unknown:
        parser.error(f"unknown directories {sorted(unknown)}")
    names = [name for name in names if name in args.only]
if args.start:
    if args.start not in names:
        parser.error("start must be a selected manifest directory")
    names = names[names.index(args.start):]
# Keep owner-reserved destinations mapped without running local recipes.
reserved = [name for name in names if plan[name] == "OWNER_TEST_PENDING"]
for name in reserved:
    print(f"Skipped {name} (OWNER_TEST_PENDING)", flush=True)
names = [name for name in names if name not in reserved]
if not names:
    sys.exit("No automated destinations selected")
failed = []
for number, name in enumerate(names, 1):
    tasks = plan[name].split(",") if args.action in ("test", "rebuild") else [args.action]
    if args.action == "rebuild":
        tasks.insert(0, "clean")
    for task in tasks:
        if (root.parent / "STOP").exists():
            sys.exit(f"Stop requested before {name} {task}")
        print(f"[{number}/{len(names)}] {name} {task}", flush=True)
        cmd = ["make", "-s", f"-j{args.jobs}", *task.split()]
        if args.mode:
            cmd += [f"MODE={args.mode}", f"BUILD_MODE={args.mode}"]
        result = subprocess.run(cmd, cwd=root / name, env=env)
        if result.returncode:
            failed.append((name, task, result.returncode))
            print("FAILED", failed[-1], flush=True)
            if task == "clean":
                break
print(f"{len(names)} directories, {len(failed)} failed invocations", failed)
sys.exit(bool(failed))
