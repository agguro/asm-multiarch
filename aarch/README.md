# AArch64 Linux examples

The existing subtree at 13e581e6a contained only LICENSE and .gitignore.
New examples target little-endian Armv8-A Linux with AAPCS64 and LP64.
Use GNU make and cross-binutils. Standalone programs use direct as and ld,
PC-relative addressing, PIE and the target interpreter. Linux syscalls
take the number in x8 and arguments in x0 through x5.

The development host provides /usr/bin/aarch64-linux-gnu-{as,ld,ar,objdump,readelf}
2.40 and /usr/bin/qemu-aarch64 7.2.22. The loader is
/usr/aarch64-linux-gnu/lib/ld-linux-aarch64.so.1. Override CROSS, QEMU or
SYSROOT on the make command line. QEMU user results are emulated.

See the [catalog](CATALOG.md) and [mapping](sources.tsv). Join baseline_group
to [the original path table](../x86_64/sources.tsv) for every historical
input and exclusion reason. x86_reference is relative to x86_64 at 13e581e6a.
Target destinations are relative to this directory. A dash means no target
assigned. [Progress](../PROGRESS.tsv) records selections by architecture
and group. The x86_64 selections supply the historical comparison list.

Run `make audit` to check mapping, documentation and assembly style.
Active Bluetooth inquiry is OWNER_IMPLEMENTATION_PENDING. All inquiry tests
are NOT_RUN / OWNER_TEST_PENDING and excluded from automation.

## Reviewed builds

Run `make`, `make debug`, `make check`, `make test` or `make clean`
from this directory. The [manifest](tools/tests.tsv) selects one reviewed
target per completed directory for tests. `make rebuild JOBS=4` cleans
each directory immediately before that target. The runner audits source
groups and destinations before invoking local Makefiles. Directories run
in sequence with JOBS workers inside each one.

## GTK checks without a target desktop

The GTK 3 window rules assemble release and debug objects for every
selection with `make variants`. They inspect AArch64 call relocations
and disassembly and compare imported names against available host
export lists. This catches spelling errors only. The host libraries
are never linked into target programs. An ASSEMBLED only message means
target linking and GUI interaction did not run. Require them explicitly
with `make link` and `make gui-test`. With a complete target sysroot,
the GUI harness runs the program under QEMU on a private host Xvfb display.

## Validation

Of 699 historical groups, 298 have AArch64 implementations. The 400
NOT_APPLICABLE groups cover 383 historical exclusions, the retired build
generator and 16 PC firmware groups. The single owner reservation is
separate. See [the catalog](CATALOG.md#pc-firmware-examples-not_applicable)
for firmware dependencies. The other 11 non-PIE groups include three
handwritten ELF inputs, five memory and string procedures and three
fixed instruction demonstrations. Only the raw image needs a fixed
load address on Arm.

The [ledger](../PROGRESS.tsv) has 423 completed selection rows. A row can
cover multiple builds or share a target with other rows. There are 356
functional QEMU user rows covering 269 source groups. The other 67 rows
distinguish 43 assembly-only selections, 16 unavailable build dependencies
and eight linked selections with unexecuted integrations. The latter
include four radio hardware cases, target Python, two zip creation cases
and graphical xterm. No native Arm or full-system execution is claimed.

The target sysroot lacks the GUI libraries. Six GTK callback harnesses
exercise synthetic events independently of a display. No target window
was tested. Where noted, QEMU runs use test doubles for Xlib, database
clients, GLib and notifications. The OpenSSL client has only offline
fixture coverage. See individual entries for missing dependencies,
including the optional C++ consumers. No Bluetooth radio test ran.

Examples of ABI checks include stack and callee-saved register sentinels,
guarded arrays, indirect callbacks and shared-object consumers. Review
the individual test contracts for scope. The audit checks source headers
and layout, the historical join, progress references, catalog links and
manifest coverage. It does not prove ABI correctness.
