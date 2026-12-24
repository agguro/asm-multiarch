# Consolidation checkpoint

Started from main 9ed3809f077505ed0a6b5fd796960750ca2beb05 after a clean
fast-forward from ddb6d28f6. Upstream is origin/main. No history rewriting
or subtree remote updates. Protected Git tree IDs:

- nasm-archive: 055ac03a26d6a9a82205e56e43c4d1919aba018f
- nasm-review: 2ecc2f7874e477810f45910aaefc9cd72c28f5c6
- former staging at 9ed3809f0: 0f92ccc0d9df232232bed9a5d966a24214a35fb7

At each checkpoint compare against the start commit with
`git diff --exit-code 9ed3809f0 -- nasm-archive nasm-review` and inspect
`git diff --name-only 9ed3809f0` for scope. Include untracked paths in status.

## Capability and milestone matrix (2026-12-22)

| Architecture | Prefix and relationship | Available | Status | Mail |
|---|---|---|---|---|
| x86_64 | x86_64, remote-asm-x86_64/main | native SSE2 through AVX2; AVX-512F+BW under Intel SDE SKX | integrated | see WORKLOG.md |
| AArch64 | aarch, remote-asm-aarch/main, add bed706ecf | aarch64-linux-gnu, qemu-aarch64 | integrated | see WORKLOG.md |
| RISC-V 64 | riscv, remote-asm-riscv/main, add e23257321, squash record e8b1fec05 | riscv64-linux-gnu, qemu-riscv64 | integrated | see WORKLOG.md |

The x86 subtree add e40a1f7e6 has mainline parent 40e5c4761 and a real second
parent fb949440cfef748a7a30361210b68d90573a176c (not a synthetic squash).
The subtree split trailer, cached remote branch and second parent agree;
the parent tree matches the starting prefix 02b3b528776ccf1da33122b32650d0c06e09c2ca.
Future owner-only export: inspect `git subtree split --prefix=x86_64` before
any separate synchronization. No duplicate aarch64 or riscv64 prefix exists.

All three GNU binutils suites (as/ld/ar/objcopy/objdump/readelf/size) are
2.40. GNU make 4.3, GDB 13.1, NASM 2.16.01 and Valgrind available. Both
QEMU user emulators are 7.2.22; cross loaders under /usr/{aarch64,riscv64}-linux-gnu/lib
(AArch64 and RV64 LP64D). No corresponding QEMU system executables on PATH.
Native Xvfb, xvfb-run, xauth, xdotool, GTK3, X11, GLib, libnotify, OpenSSL,
SQLite and libzip present; no cached MySQL/MariaDB client. Cross sysroot
lib directories lacked GTK, X11 and GLib. Recheck at each gate. Local
/usr/sbin/sendmail resolves to msmtp, not on PATH; no probe mail sent.
Never submit before validation and push. Record submission state here first.

## Inventory and resume

- [Progress](PROGRESS.tsv) joins [sources](x86_64/sources.tsv) by group.
  The ledger starts with 285 staging groups, a shared modulo template,
  27 individual exception paths needing review and 383 historical exclusions.
  These are work keys, not a count of verified distinct algorithms.
- [Baseline](x86_64/baseline.tsv) records tracked inputs and recipe hints.
  Reproduce from the root with `python3 x86_64/tools/inventory.py | cmp - x86_64/baseline.tsv`.
  It reads all blobs in the four scoped trees; pattern matches do not
  evaluate Make, expand macros or substitute for manual variant review.
  Compare local includes, build overrides, assets and sibling differences
  per group before marking complete. Audit non-assembly entry points too.
- Original staging map at 9ed3809f0:x86_64_consolidated/sources.tsv:
  494 rows (194 review, 300 subtree). The 577 archive ASM paths comprise
  194 paired with review plus 368 bundled fixtures, 10 templates and five
  excluded challenge sources. Staging has 301 .s files, 176 program and
  109 module recipes. No inherited test results count toward completion.
- Order: preflight and mechanical style checks; independent bubblesort
  acceptance case; strings, conversion, I/O, math, time and system modules
  before callers; grouped algorithm and TUI demos; remaining Linux categories,
  isolated GUI/IPC and optional hardware cases; non-PIE and manual audit;
  integration gate in TASK.md. Review dependencies before selecting the next
  key. Preserve the existing subtree builds until validated replacements exist.
- Resume with git status, ff-only update, instructions, then IN_PROGRESS rows
  before PENDING. A path reference in progress means the commit introducing
  that maintained file; use git log --diff-filter=A -- path. No migration to
  the next architecture until the preceding completion gate.

## Recovery check at 48075a97b

Run python3 x86_64/tools/progress.py for current counts and recorded
blockers. The initial 313 groups gained a separate TUI sleep program;
111 groups were complete at this checkpoint, 203 pending, 383 excluded.
All current lib/ keys have been handled; subsequent example reviews may
identify more. The optional qmake generator is unavailable; direct debug
and release greeting tests passed. Intel SDE SKX resolves the AVX-512
runtime gap for the three ZMM ASCII routines (not native execution).

Re-ran the local test targets for strings, conversion, io, math, time,
system and legacy strlen; case-test-sde; test-all for bubblesort, Josephus,
Sudoku, sleep and all four greetings; and variants for arguments and cwd.
All commands returned zero. Build-system-specific smoke results are recorded
separately. This is not the architecture gate. Continue the TUI queue with
synthetic inputs, then remaining categories. Reconcile old subtree callers
and duplicate paths before final integration; do not remove staging yet.

## Integration checkpoint · 2026-12-22

Use the [architecture guide](x86_64/README.md) and
[catalog](x86_64/CATALOG.md). The [test manifest](x86_64/tools/tests.tsv)
covers 207 build directories. The mapping now includes all 301 staging
assembly files, including the shared Linux entry adapter. The protected
baseline contains 1,372 distinct .s and .asm paths, counting exclusions.
Source map rows can share an input or destination.

| Coverage | x86_64 | aarch | riscv |
| --- | --- | --- | --- |
| Source groups | 315 complete including one retired build group, 1 owner reservation, 383 historical exclusions | [298 complete](aarch/sources.tsv), 400 not applicable, 1 owner reservation | [298 complete](riscv/sources.tsv), 400 not applicable, 1 owner reservation |
| Local build and static checks | 207 mapped directories, 206 eligible | 175 example, 23 library and 1 raw image directories | 175 example, 23 library and 1 raw image directories |
| Clean validation | 206 directories, 435 invocations, zero failures | 199 reviewed targets, zero failures | 199 reviewed targets, zero failures |
| Historical exceptions | All 27 non-PIE keys mapped, full system boot unverified | 11 ported, 16 PC firmware groups not applicable | 11 ported, 16 PC firmware groups not applicable |
| Commit, push, milestone mail | See WORKLOG.md for commit and submission | See WORKLOG.md | See WORKLOG.md |

Run `make -C x86_64 audit` to reproduce the mapping, mechanical style
and protected-path checks. The local validation used four make jobs
per directory. The first clean 201-directory run passed. A second run with additional
variants exposed a race in the postrequest and querystring recipes.
The recursive test and install calls could write the same objects.
After separating the calls, all six affected CGI selectors passed from
clean builds with both four and eight jobs. A 15-directory clean retry
covered those six plus nine library destinations, including six newly
independent builds. Comparing the second run and retry command lists
against tools/tests.tsv left no missing selections. On December 22, after generator retirement,
`make -C x86_64 rebuild JOBS=4` passed in one uninterrupted invocation.
All 437 clean and test commands matched the manifest in order across
207 directories. The local log is x86_64/build/dec22.log. The audit
also passed for 376 maintained source, include and linker files.

The supplemental targets include the historical GTK links, Automake,
CMake, C++ array consumer, math probes, both full fork timings, the flush
timeout radio build and the new boot image carriers. The independent
terminal wrapper passed all 22 selected directories.

The progress ledger has 375 in-scope selection rows. Of those, 287
record native functional tests, 41 native GUI checks, eight QEMU user
checks, four Intel SDE checks and 14 simulated BIOS checks. Rows can
refer to the same executable or test. Five generator rows are retired and sixteen other rows have no runtime
pass. See the individual entries for missing dependencies and hardware.
The 437-command run predates the owner decision in 385ead9d2.
The earlier synthetic response results cover only the offline decoder.
Under e4a9e004f, active Bluetooth inquiry on all three architectures
is OWNER_IMPLEMENTATION_PENDING and excluded from the migration gate. Its runtime
status is NOT_RUN / OWNER_TEST_PENDING. The owner reserves all inquiry
testing. The manifest keeps 207 mapped directories, with 206 eligible
for automated runs. No live radio was exercised.
System QEMU was unavailable. The direct transition to long mode has
component tests only. MySQL client libraries, Qt Widgets, xterm, zip,
mkisofs and two original GUI assets were unavailable. See the local
READMEs for fixture and asset substitutions.

The retired qmake generators are recorded as NOT_APPLICABLE.
The assembly main examples remain available as hello-main and
mysqlversion. The [recipe index](x86_64/recipes.tsv) covers 536
historical build descriptions. Ten lack a local assembly prerequisite.
The widget host now uses Qt tools directly. It has no recorded GUI pass.

The first 210 commits since d6c793165 were pushed and verified through
1f3f4fbd3. The regenerated baseline inventory matched byte for byte.
The original subtree add e40a1f7e6 remains an ancestor. The archive,
review and staging trees match their recorded Git tree IDs. No milestone email was sent at that checkpoint.

## Owner-reserved test run · 2026-12-22

After 043a05f98, the clean rebuild with JOBS=4 returned zero in all
206 eligible directories. All 435 invocations matched the manifest in
order. The sole mention of the inquiry directory in the local log
`x86_64/build/owner-reserved.log` was the initial skip notice.
No inquiry test was run. The raw implementation remains outstanding.

## Staging reconciliation

The baseline inventory reproduced byte for byte. All 301 staging assembly
paths have final destinations. All eight PNG files have identical blobs
under x86_64. The runtime loader survives in
[x86_64/examples/database/mysql.inc](x86_64/examples/database/mysql.inc)
with a direct binding option. The [environment script](x86_64/examples/ipc/exeapp3/test.sh)
retains both output cases. Only the baseline inventory tool names staging
outside historical notes and tables. It reads Git objects at 9ed3809f0.
The [original comparison](x86_64-vs-nasm-review.md) remains historical.

## x86_64 integration · 2026-12-22

Cleanup a3e48fc26 removed only the 887 tracked staging files. The audit
still covers 1,372 paths and 376 style-checked files. The 206-directory
results above apply unchanged. No maintained assembly changed after that
run. The 22 library destinations include string, conversion, array,
IPC and system entry routines. ABI work included the X11 stack alignment
fix, callback tests in lib/oop and the timeout ioctl argument order.
Both protected trees match the IDs above and e40a1f7e6 remains an ancestor.
Active inquiry and all its tests remain with the owner. Phase 2 starts
with the existing aarch subtree inventory.

## AArch64 first integration · 2026-12-22

The aarch prefix at 13e581e6a had only a license and ignore rules.
[Target mapping](aarch/sources.tsv) joins to the historical inputs by
group. The [catalog](aarch/CATALOG.md) links to the AAPCS64 APIs.
The first 26-directory clean rebuild through parsejsonobject passed
with four jobs per directory. The ledger then counted 22 complete
groups, 292 pending, 384 historical exclusions or retirements and one
owner reservation. Execution used QEMU user. The Python ctypes consumer
needs a target interpreter. Its library was tested through a target PIE.
Radio builds received static checks only. The owner reservation covers
all inquiry activity and remains excluded from the runner.

## AArch64 integration · 2026-12-22

At 5f5188e01, `make -s -C aarch rebuild JOBS=4` exited zero. All 199
reviewed test-all selections matched the manifest in order. The run
included 82 assembly-only GUI builds across release and debug. No
target windows ran. The [validation notes](aarch/README.md#validation)
break down the 423 selection records, including missing dependencies
and 356 functional QEMU user records. All 397 assembly and include files
passed mechanical checks. Progress references and catalog paths resolved.
The bed706ecf subtree add remains an ancestor. Archive and review IDs
match the baseline and x86_64 retains tree 565eca25b1a63b77428d712225f9a3ace68a080e
from 13e581e6a. No tracked Arm ELF or archive build products were found.

## RISC-V 64 integration · 2026-12-22

At 5d74b9690, `make -s -C riscv rebuild JOBS=4` exited zero. All 199
reviewed targets matched the manifest in order. The release and debug
runs included 82 assembly-only builds. Of 348 completed selection
records, 282 cover functional QEMU user tests across 269 groups.
The [validation notes](riscv/README.md#validation) detail the other
66 records and RV64GC LP64D requirements. Six synthetic GTK callback
harnesses ran without target windows. Optional vector tests used
VLEN 128 and 256. No native hardware or radio tests ran.

The audit reconciled the catalog and ledger and checked 398 new assembly,
include and linker files. The e23257321 subtree add remains an ancestor.
Only the build ignore rule changed among 45 original paths. No new ELF
or archive products were tracked. Archive and review trees match
9ed3809f0. The x86_64 and aarch trees match 23d4f5d67.
