# GNU as examples and reusable routines for Linux x86-64

Start with the [catalog](CATALOG.md) for a program or API, then use its
local Makefile. [sources.tsv](sources.tsv) maps the archive, conversion
review, existing subtree and staging files to maintained destinations.
[PROGRESS.tsv](../PROGRESS.tsv) records variant outcomes and exceptions.
See the [recipe index](recipes.tsv) for baseline build descriptions and missing inputs.
Historical paths beginning with `x86_64_consolidated/` in local notes
and tables identify inputs at commit `9ed3809f0`. Use
`git show 9ed3809f0:<original-path>` from the repository root to read
one. Use the destination column in sources.tsv for the current version.

## Building one example

From this directory, the following commands build the last-swap sort,
check its executable and exercise all three algorithms on both datasets.

```sh
make -C examples/algorithms/bubblesort OPTIMIZE_STEP=2 check
make -C examples/algorithms/bubblesort test-all
make -C lib/strings test
```

Programs use AT&T syntax and GNU binutils. Most Linux examples link
directly as PIE and use an assembly entry point. Check each local README
for dependencies and CPU features. The [system entry adapter](lib/system/README.md)
can call an assembly main with argc, argv and envp. Public register
contracts and clobbers appear in module documentation and source headers.
The [non-pie](non-pie/) examples include i386 programs, hand-built ELF
files and BIOS code with their own entry and layout rules.

## Architecture checks

| Command | Scope |
| --- | --- |
| `make`, `make debug` | Build each maintained destination in its default configuration, selecting release or debug where available |
| `make audit` | Check protected trees, ledger, source coverage, catalog paths and mechanical style |
| `make check BUILD_MODE=release` | Audit and apply local build and static checks |
| `make test` | Exercise the [reviewed test selections](tools/tests.tsv) |
| `make rebuild` | Clean each destination immediately before its tests |
| `make clean` | Remove the local products of the listed destinations |
| `./test_tui.sh` | Run the terminal subset using its local input fixtures |

Bluetooth inquiry is OWNER_IMPLEMENTATION_PENDING with testing
NOT_RUN / OWNER_TEST_PENDING. The runner skips
`examples/bluetooth/hci_inquiry_scan` for every action and reports
only the remaining directories in its execution count.

The runner processes directories in order with four jobs within each
local make. Set JOBS to change that limit. It checks the source map before
starting. Use `python3 tools/validate.py rebuild --start examples/gui/aboutbox`
to resume at a directory after interruption. A failed command makes the
overall run fail. See [tool notes](tools/README.md) for the scope of each check.

The full suite needs Python 3, GNU make, GNU binutils, GDB, optional build
generators and host libraries used by the examples, Xvfb with X authentication
and input automation, qemu-i386, libx86emu.so.3 and Intel SDE for the SKX
runs. Individual targets have narrower prerequisites. Tests use synthetic
inputs, local sockets, private displays and disposable data. The runner
does not select radio execution, firmware on physical devices, live services
or system installation. Profiling and external client builds have separate
local targets. Read the recorded limitations before interpreting test counts.

The manifest replaces recursive discovery of historical Makefiles and
the old top-level references to missing utils objects. Until integration
and focused commits are verified, older source paths remain available for
comparison. Use the catalog for current entry points. The existing Git
subtree prefix and its history must be preserved.
