Run `python3 x86_64/tools/style.py path/to/source.s ...` from the repository
root with the maintained files only. Local check targets supply these paths.
The checker rejects out-of-prefix paths and wrong extensions. It checks header
fields, tabs, whitespace, labels, indentation and syntax. Linker scripts have
different grammar, so only file, header and whitespace rules apply to them.
Review ABI, comments, data layout and algorithm by hand. Inventory generation
is separate; see the root MIGRATION.md.

Run python3 x86_64/tools/progress.py at restart and before pushes. It joins
the x86_64 ledger to the coverage map, checks completed destinations and
references, reports unavailable variants and counts unique groups separately
from excluded inputs. It also checks the tracked protected trees against
the original baseline. It is not a functional test or a substitute for
reviewing pending sources and newly discovered variants.

## Whole-tree validation

`audit.py` compares the original .s and .asm path set to the source map,
checks the catalog links and runs the style rules on changed or new
assembly, include and linker files since 9ed3809f0. It excludes deleted
baseline files. Historical input rows can point at multiple implementations.
Mapping coverage alone says nothing about runtime equivalence.

`tests.tsv` contains one architecture-relative build directory per line,
then a tab and a comma-separated sequence of local make invocations.
`validate.py` checks the set of destinations against sources.tsv and
passes the selected arguments directly to make. Keep test selections
explicit. Avoid automatic discovery of historical build or run targets.
The static check covers the selected default configuration. Variant
targets perform their own additional inspections. Optional unavailable
variants remain documented in the root progress ledger.

Retry an explicit subset after a failure, for example
`python3 tools/validate.py rebuild --jobs 4 --only examples/cgi/querystring examples/cgi/postrequest`
from x86_64. The tool rejects unknown directories, keeps manifest order and
checks the full mapping first.

An entry marked `OWNER_TEST_PENDING` stays in the source coverage map.
The runner skips its entire local Makefile for all actions, including
clean and rebuild, and reports the skip separately from executed counts.
A selection containing only reserved entries exits without running make.

## Historical recipes

Run `python3 -BE x86_64/tools/recipes.py | cmp - x86_64/recipes.tsv`
from the repository root. The [recipe index](../recipes.tsv) links
the baseline locations of Makefiles, make.sh, project files and related
build descriptions to possible groups via their directory and descendants.
Parent Makefiles can have many candidates. This is a navigation aid.
The index does not execute recipes or establish algorithm equivalence.

Ten recipes refer to assembly files absent at the expected location.
The Python binding has a subtree source. Four MySQL recipes have related
examples with other filenames. The SQLite creation recipe overlaps the
open demonstration's creation test. The four remaining SQLite recipes
name option listing, option checks, thread safety and library version
queries with no local implementation. None of these ten historical
recipes is counted as a successful build. Six project files and the
widget generator script are retired. Original inputs remain available
at the migration baseline.
