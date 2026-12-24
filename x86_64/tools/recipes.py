"""List historical recipe locations and candidate source groups without running Make."""
from collections import defaultdict
import csv
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
groups = defaultdict(set)
retired = set()
with (root / "sources.tsv").open() as stream:
    for row in csv.DictReader(stream, delimiter="\t"):
        source = Path(row["input"])
        if source.suffix == ".pro":
            retired.add(source)
        if not row["baseline_group"].startswith("excluded/"):
            for parent in source.parents:
                groups[parent].add(row["baseline_group"])

# Missing local prerequisites are identified by their basename in the
# original recipe. Related examples do not establish source equivalence.
missing = {
    "mysql-client-info": ("getclientinfo", "database/mysqlclientinfo"),
    "mysql-server-info": ("getserverinfo", "database/mysqlserverinfo"),
    "mysql-show-databases": ("showdatabases", "database/mysqldatabase"),
    "mysql-uuid": ("uuid", "database/mysqluuid"),
    "sqlite-available-compile-options": ("sqlite-compileoptions", "-"),
    "sqlite-check-compile-option": ("sqlite-checkcompileoption", "-"),
    "sqlite-check-thread-safety": ("sqlite-threadsafe", "-"),
    "sqlite-create-a-database": ("sqlite-createdatabase", "database/sqlite-opendatabase"),
    "sqlite-get-version": ("sqlite-version", "-"),
}
writer = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
writer.writerow(("baseline_recipe", "relationship", "candidate_groups"))
with (root / "baseline.tsv").open() as stream:
    for row in csv.DictReader(stream, delimiter="\t"):
        path = Path(row["path"])
        if row["scope"] != "review":
            continue
        if path.name.lower() not in ("makefile", "make.sh", "cmakelists.txt",
                                    "gnumakefile", "makefile.am") and path.suffix not in (".mk", ".pro"):
            continue
        matches = sorted(groups[path.parent])
        if path in retired or path.as_posix().endswith("/QT/qtwidgetnasm/make.sh"):
            kind = "RETIRED generator"
        elif path.as_posix() == "nasm-archive/python/Makefile":
            kind = "missing libpyfunctions.asm, related subtree binding"
            matches = ["bindings/libpyfunctions"]
        elif path.parent.name in missing and not matches:
            name, group = missing[path.parent.name]
            kind = f"missing {name}.asm, related examples only"
            matches = [group]
        elif not matches:
            sys.exit(f"Review unmapped recipe {path}")
        else:
            kind = "directory and descendants"
        writer.writerow((path, kind, ";".join(matches)))
