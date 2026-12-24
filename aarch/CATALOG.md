# AArch64 catalog

See [sources.tsv](sources.tsv) for all 699 groups and historical exclusions.
The [validation summary](README.md#validation) distinguishes object checks,
fixture tests under QEMU user and unavailable system integrations.
The obsolete qmake build variant is retired. Bluetooth inquiry is
OWNER_IMPLEMENTATION_PENDING with tests NOT_RUN / OWNER_TEST_PENDING.

## Algorithms

[bubble_sort](examples/algorithms/bubblesort/README.md) sorts signed 64-bit
arrays and returns comparisons and swaps. Armv8-A AAPCS64, no libraries.
All three bounds and both datasets passed QEMU user tests.

[Josephus](examples/algorithms/josephus/README.md) demonstrates the Armv8-A
carry rotation with lib/math and lib/io. Both QEMU register checks passed.

[solve_sudoku](lib/algorithms/README.md) validates and fills a 9 by 9 grid.
Armv8-A AAPCS64, no dependencies. QEMU passed 332 cases per mode.

[Sudoku demonstration](examples/algorithms/sudoku_solver/README.md) uses
solve_sudoku and write_span. QEMU verified the display and write failure.

## Strings

[strlen, strlen32 (also _strlen) and strlen_neon](lib/strings/README.md) count bytes using scalar
Armv8-A or optional ASIMD aligned loads. Both AAPCS64 leaves passed QEMU
user guard tests. No library dependencies.

## Descriptor I/O

[write_span and print_stringz](lib/io/README.md) write counted or terminated
bytes. Armv8-A AAPCS64, scalar strlen for strings. QEMU pipe tests passed.

## Math

[nlz_bisect and rotateLeft](lib/math/README.md) implement unsigned leading
zero counts and Josephus survivor positions with Armv8-A integer operations.
Both AAPCS64 functions passed 677 QEMU user cases per mode.

## Python bindings

[square](examples/bindings/libpyfunctions/README.md) returns the low 64 bits
of a square. Both Armv8-A AAPCS64 shared variants passed QEMU caller tests.
The ctypes demo needs target Python, unavailable here.

## Bluetooth

[parse_bdaddr and format_bdaddr](lib/bluetooth/README.md) convert address
strings and socket octets. Armv8-A AAPCS64 leaves with no dependencies.
QEMU verified both directions using only memory and file I/O.

[L2CAP client](examples/bluetooth/l2cap-client/README.md) packs a 14-byte
endpoint and sends one packet using address and I/O helpers. QEMU Unix
fixture passed. Radio builds have static checks only.

[RFCOMM client](examples/bluetooth/rfcomm_client/README.md) uses address
and I/O helpers for a channel-one stream. QEMU Unix fixture passed.
Radio builds have static checks only.

[RFCOMM server](examples/bluetooth/rfcomm_server/README.md) displays one
peer and receives a block with address and I/O helpers. QEMU Unix fixture
passed. Radio builds have static checks only.

[set_flush_timeout](examples/bluetooth/set_flush_timeout/README.md) uses
address and I/O helpers for an existing ACL link. Armv8-A AAPCS64.
QEMU Unix controller fixture passed. Radio builds have static checks only.

## CGI

[cgiroot](examples/cgi/cgiroot/README.md) reports the working directory
with a growable buffer and write_span. Both QEMU modes passed.

## Terminal examples

[cwd](examples/tui/cwd/README.md) preserves 16-byte and 64-byte growth,
using write_span and optional strlen. Both QEMU variants passed.

[cookies and setcookie](examples/cgi/cookies/README.md) return four dummy
cookies via write_span. Both responses passed QEMU user tests.

[jsonobject](examples/cgi/jsonobject/README.md) returns one of two JSON
schemas via write_span. Both passed exact QEMU user response checks.

[downloaddata](examples/cgi/downloaddata/README.md) sends linked code bytes
using write_span. QEMU output matched the independently extracted section.

[downloadfile](examples/cgi/downloadfile/README.md) serves a fixed PNG
via openat, fstat, brk and write_span. Three QEMU layouts passed.

[cgi_lookup and cgi_read_post](lib/cgi/README.md) read environment values
and bounded bodies. Armv8-A AAPCS64, exclusive brk ownership. Seven QEMU
cases passed per build.

[hexdump](examples/cgi/hexdump/README.md) renders 32-column POST panels
with cgi_read_post and write_span. QEMU verified the 1 MiB limit.

[rawpostdata](examples/cgi/rawpostdata/README.md) renders 16-column POST
panels with packed hex digits. QEMU verified the 5,120-byte boundary.

[webvars](examples/cgi/webvars/README.md) escapes synthetic environment
entries as spans or table rows. Both modes passed QEMU user tests.

[querystring and geturlparams](examples/cgi/querystring/README.md) render
GET fields via cgi_lookup and write_span. Both passed QEMU user tests.

[postrequest and getpostparams](examples/cgi/postrequest/README.md) show
the declared length and two views of a body. Both passed QEMU user tests.

[parsejsonobject](examples/cgi/parsejsonobject/README.md) converts a POST
body to JSON strings with cgi_read_post and write_span. Both QEMU modes
passed boundary and escaping tests.

## System

[_start for assembly main](lib/system/README.md) passes argc, argv and
envp and exits with the returned status. Armv8-A AAPCS64. QEMU verified
the initial frame and success and failure statuses in both modes.

## Process helpers

[wait_child](lib/ipc/README.md) reaps one selected Linux child. Also includes the three-register decimal_line formatter tested at UINT64_MAX.
Armv8-A AAPCS64. All three selectors passed QEMU user tests.

## Archive utilities

[unzip](examples/compression/unzip/README.md) uses clone, wait_child and write_span.
QEMU launcher and host unzip passed synthetic extraction tests.

[unzip_docx_hack](examples/compression/unzip_docx_hack/README.md) uses clone, wait_child and write_span.
QEMU launcher and host unzip passed synthetic extraction tests.

[zip](examples/compression/zip/README.md) uses clone, wait_child and write_span.
QEMU launcher errors passed. Host zip unavailable.

[zip_docx_hack](examples/compression/zip_docx_hack/README.md) uses clone, wait_child and write_span.
QEMU launcher errors passed. Host zip unavailable.

## Conversion

[Bcd2bin](examples/conversion/bcd2bin/README.md) reverses double dabble
with nlz_bisect. AAPCS64, 11,632 QEMU cases per mode.

[Bin2bcd](examples/conversion/bin2bcd/README.md) packs the low sixteen
decimal digits with nlz_bisect. AAPCS64, 11,636 QEMU cases per mode.

[Bits128ToBinary](examples/conversion/bits128tobinary/README.md) writes 128 fixed-width
digits with registers and flags preserved. QEMU verified 387 inputs per mode.

[Bits128ToDecimal](examples/conversion/bits128todecimal/README.md) writes 39 fixed-width
digits with registers and flags preserved. QEMU verified 387 inputs per mode.

[Bits128ToHexadecimal](examples/conversion/bits128tohexadecimal/README.md) writes 32 fixed-width
digits with registers and flags preserved. QEMU verified 387 inputs per mode.

[Bits128ToOctal](examples/conversion/bits128tooctal/README.md) writes 43 fixed-width
digits with registers and flags preserved. QEMU verified 387 inputs per mode.

[Rotatenbitsleft](examples/conversion/rotatenbitsleft/README.md) preserves
the historical symbol for rotateLeft. QEMU verified 424 rotations per mode.

## Database

[mysqlclientinfo](examples/database/mysqlclientinfo/README.md) reports the client
version from process entry. QEMU fixture passed. System library unavailable.

[mysqlversion](examples/database/mysqlversion/README.md) reports the client
version from a returning main. QEMU fixture passed. System library unavailable.
- [mysqlserverinfo](examples/database/mysqlserverinfo/README.md) — Print the server version returned by mysql_get_server_info, for example `MySQL server info: fixture-9`. Armv8-A PIE, glibc, QEMU direct and runtime fixtures passed. System library unavailable.
- [mysqldatabase](examples/database/mysqldatabase/README.md) — Stream SHOW DATABASES through mysql_use_result and write_span, one name per line. The fixture returns alpha and test%db and can inject SQL NULL or a fetch failure. Armv8-A PIE, glibc, QEMU direct and runtime fixtures passed. System library unavailable.
- [mysqluuid](examples/database/mysqluuid/README.md) — Stream SELECT UUID() with mysql_use_result and write_span. Expect one server-generated UUID followed by a newline. The fixture supplies a fixed UUID. Armv8-A PIE, glibc, QEMU direct and runtime fixtures passed. System library unavailable.
- [SQLite open](examples/database/sqlite-opendatabase/README.md) — AAPCS64 direct PIE with target glibc. QEMU fixture passed, system SQLite unavailable.

## Parity and error correction

- [parity64 / parity](examples/ecc/calculateparity/README.md) — lib/ecc/parity.s, AAPCS64 x0 XOR fold. Armv8-A PIE with write_span, even and odd QEMU checks passed.
- [checkparitybit, checkparity and checkparity63](examples/ecc/checkparitybit/README.md) — lib/ecc/checkparity.s, Armv8-A AAPCS64 byte and quadword checks with write_span. Three QEMU configurations passed.
- [hamming84](examples/ecc/hammingcode/README.md) — lib/ecc/hamming.s, Armv8-A AAPCS64 nibble encoder with write_span. Both lengths passed QEMU checks.
- [ECC library](lib/ecc/README.md) — six scalar AAPCS64 exports, static and shared linkage verified under QEMU.

## GLib collections

- [GLib hash](examples/glib/hash/README.md) — Insert ten pairs using pointer keys and print the seven remaining entries. Armv8-A PIE fixture passed under QEMU. System GLib unavailable.
- [GLib list](examples/glib/list/README.md) — Build a singly linked list, look up four names, reverse it and sort both ways. Armv8-A PIE fixture passed under QEMU. System GLib unavailable.
- [GLib tree](examples/glib/tree/README.md) — Look up Fred, report tree statistics and stop traversal after four sorted nodes. Armv8-A PIE fixture passed under QEMU. System GLib unavailable.

## GTK 3

- [aboutbox](examples/gui/aboutbox/README.md) — Compare a fresh About dialog per click with a reusable hidden dialog. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [appiconmemory](examples/gui/appiconmemory/README.md) — Reuse an embedded GdkPixbuf for a window icon and its centered image. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [applicationicon](examples/gui/applicationicon/README.md) — Load a file icon and keep the window usable after errors. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [centeredwindow](examples/gui/centeredwindow/README.md) — Request a centered 230 by 150 window before mapping. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [colorselection](examples/gui/colorselection/README.md) — Apply a foreground color to the sample label on OK. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [fontselection](examples/gui/fontselection/README.md) — Apply a font selection with or without closing the dialog. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [disconncallback](examples/gui/disconncallback/README.md) — Connect and disconnect a click handler by its full 64-bit ID. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [dragndrop](examples/gui/dragndrop/README.md) — Move an undecorated 230 by 150 window on a single left press. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [entersignal](examples/gui/entersignal/README.md) — Change the window background when the pointer crosses the button. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [eventssignals](examples/gui/eventssignals/README.md) — Print one line per button activation. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtk3-window](examples/gui/gtk3-window/README.md) — Create a GtkApplication and activate a window from a separate object. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkalignment](examples/gui/gtkalignment/README.md) — Anchor two buttons at the bottom right with nested GtkAlignment widgets. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkbutton](examples/gui/gtkbutton/README.md) — Close the icon-bearing window with a Quit button. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkcheckbutton](examples/gui/gtkcheckbutton/README.md) — Toggle the parent title with an initially checked button. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkcombobox](examples/gui/gtkcombobox/README.md) — Show a selected Linux distribution below a six-item selector. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkentry](examples/gui/gtkentry/README.md) — Mirror entry edits in a live preview label. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkfixed](examples/gui/gtkfixed/README.md) — Place three buttons at fixed offsets inside a centered window. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkframe](examples/gui/gtkframe/README.md) — Compare four frame shadows in a homogeneous GTK table. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkiconview](examples/gui/gtkiconview/README.md) — Scale four embedded PNGs into a scrollable distribution grid. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkmarkuplabel](examples/gui/gtkmarkuplabel/README.md) — Center a multiline GTK label with nested markup. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkseparators](examples/gui/gtkseparators/README.md) — Separate two wrapping labels with a padded horizontal rule. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkstatusbar](examples/gui/gtkstatusbar/README.md) — Show the last clicked button label in the status bar. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtktable](examples/gui/gtktable/README.md) — Lay out a calculator keypad using a four-by-four GtkTable. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [gtkvbox](examples/gui/gtkvbox/README.md) — Set the window title from any of five buttons. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [imagemenu](examples/gui/imagemenu/README.md) — Open File with Alt+F and exit with Ctrl+Q or Quit. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [simplemenu](examples/gui/simplemenu/README.md) — Exit a simple GTK application from File > Quit. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [statusbar](examples/gui/statusbar/README.md) — Show and hide a status bar from a View menu. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [toolbar](examples/gui/toolbar/README.md) — Arrange stock actions in an icon-only toolbar. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [undoredo](examples/gui/undoredo/README.md) — Enable Undo and Redo according to a counter from zero to five. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [inc-dec](examples/gui/inc-dec/README.md) — Increment and decrement a signed 64-bit counter. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [move-event](examples/gui/move-event/README.md) — Report position and dimensions in the window title. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [msgdialogs](examples/gui/msgdialogs/README.md) — Open four message types from a two-by-two button table. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [simplewindow](examples/gui/simplewindow/README.md) — Show a titled top-level window with GTK defaults. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [timer](examples/gui/timer/README.md) — Gate one repeating GLib timeout with a checkbox. Armv8-A objects checked. Target GTK missing, GUI unrun.
- [windows](examples/gui/windows/README.md) — Combine a read-only text view with four sidebar buttons. Armv8-A objects checked. Target GTK missing, GUI unrun.

## Qt helpers and X11

- [getunicode and setunicode](lib/qchar/README.md) — AAPCS64 UTF-16 units in x0. Static and shared QEMU probes passed without Qt.
- [sayhello](lib/sayhello/README.md) — AAPCS64 x0 borrowed UTF-16LE greeting. Both links verified under QEMU. Optional Qt consumer unavailable.
- [x11hello](examples/gui/x11hello/README.md) — Draw a square and greeting on each exposure and quit on a key press. AAPCS64 PIE tested with QEMU fixtures. Real Xlib missing.
- [x11info](examples/gui/x11info/README.md) — Report the selected display, width, height, descriptor and root depth. AAPCS64 PIE tested with QEMU fixtures. Real Xlib missing.

## Processes, signals and IPC

- [hello](examples/ipc/hello/README.md) — Print Hello world! and a newline without arguments. Armv8-A PIE. QEMU empty environment and failed output passed.
- [exeapp1](examples/ipc/exeapp1/README.md) — Launch the sibling greeting with empty or named argv. Armv8-A PIE. four QEMU runs passed including execve traces and missing child after replacing the child interpreter dependency that caused exit 255.
- [Unsigned decimal](lib/conversion/README.md) — Armv8-A reciprocal multiply, static and shared builds, guarded QEMU probe.
- [Arguments](examples/tui/arguments/README.md) — Armv8-A PIE, division and reciprocal variants, seven QEMU cases each.
- [exeapp2](examples/ipc/exeapp2/README.md) — Pass hello and world to the argument display. Armv8-A PIE. six QEMU runs passed exact execve vectors, output and missing child.
- [exeapp3](examples/ipc/exeapp3/README.md) — Pass a single environment entry to a local Bash script. Armv8-A PIE. both QEMU modes passed vector, output, missing script and unset variable checks.
- [exeapp4](examples/ipc/exeapp4/README.md) — Inspect browser arguments offline using a local assembly probe. Armv8-A PIE. four QEMU runs passed exact launch traces, NUL boundaries, both environment orders, rejection and missing child.
- [forkprimer](examples/ipc/forkprimer/README.md) — Report parent and child PIDs and an interactive exit status. Armv8-A PIE. 13 QEMU PID and status cases plus output failure per mode passed.
- [forkdemo](examples/ipc/forkdemo/README.md) — Animate three binary counters with distinct periods and process IDs. Armv8-A PIE. fast QEMU tests passed both modes including three PID sequences, final wait and failed write.
- [read_exact](lib/io/README.md) — Armv8-A record input, partial reads and EOF tested via QEMU.
- [pipedemo1](examples/ipc/pipedemo1/README.md) — Exchange three eight-byte records through one anonymous pipe. Armv8-A PIE. both QEMU modes passed greetings, descriptor exhaustion and output failure.
- [pipedemo2](examples/ipc/pipedemo2/README.md) — Send three numbered greetings from a child to its parent. Armv8-A PIE. both QEMU modes passed exact receipt, descriptor exhaustion and output failure.
- [pipedemo3](examples/ipc/pipedemo3/README.md) — Display a paragraph in plain or counted pipe reads. Armv8-A PIE. four QEMU runs passed row boundaries, descriptor exhaustion and child output failure.
- [pipedemo4](examples/ipc/pipedemo4/README.md) — Report pipe descriptors with writev or sequential writes. Armv8-A PIE. four QEMU runs passed small and multi-digit descriptors and failure cases, release traces confirmed one writev versus three stdout writes.
- [pipedemo5](examples/ipc/pipedemo5/README.md) — Send a sentence across a fork and check the writer’s exit status. Armv8-A PIE. four QEMU runs passed dialogue order, descriptor exhaustion and output failure.
- [pipedemo6](examples/ipc/pipedemo6/README.md) — Select an acknowledged byte stream or a supervised command pipeline. Armv8-A PIE. four QEMU runs passed stream or synthetic counts, descriptor exhaustion and output failure.
- [lockdemo](examples/ipc/lockdemo/README.md) — Coordinate readers and writers with advisory file locks. Armv8-A PIE. four QEMU runs passed two readers, two serialized writers, missing and symlink rejection and unchanged contents.
- [speak and tick](examples/ipc/fifo/README.md) — Armv8-A PIE, both QEMU modes passed both startup orders, 1 to 300 bytes, EOF, cleanup, file and link collisions.
- [install_signal](lib/ipc/README.md) — Linux Armv8-A signal action and repeated self-delivery under QEMU.
- [sigint](examples/ipc/sigint/README.md) — Interrupt a line read with SIGINT and resume input. Armv8-A PIE. both QEMU modes passed seven line boundaries and two SIGINT deliveries.
- [sigusr](examples/ipc/sigusr/README.md) — Report a PID once per second until SIGUSR1 arrives. Armv8-A PIE. both QEMU modes passed PID, SIGSTOP, SIGCONT, SIGUSR1 and output failure.
- [sigfpe](examples/ipc/sigfpe/README.md) — Handle a self-directed SIGFPE on reaching a zero divisor. Armv8-A PIE. four QEMU runs passed explicit signal, exit or retry and failed diagnostic checks.
- [threads](examples/ipc/threads/README.md) — Share a budget of 100,000 colored lines across three Linux threads. Armv8-A PIE. five QEMU runs per mode passed three writers, 100000 lines and failed output with CLONE_SYSVSEM retry.
- [ipc_key](lib/ipc/README.md) — Armv8-A Linux file metadata key compared with libc ftok under QEMU.
- [kirk and spock](examples/ipc/queues/README.md) — Armv8-A PIE, both QEMU modes passed ftok, exclusive collision, binary and boundary payloads and verified queue removal.
- [semdemo and semrm](examples/ipc/semaphores/README.md) — Armv8-A PIE, after fixing partial prompt reads three runs per mode passed rollback, receipt guard, SEM_UNDO, PTY restoration and verified removal.
- [notify](examples/ipc/notify/README.md) — Armv8-A PIE, QEMU fixture passed. Target libnotify and GObject missing, system GUI unrun.
- [extxterm](examples/ipc/extxterm/README.md) — Armv8-A start and main PIE and fixed main. Private PTY passed, graphical xterm missing.

## Formatting and library linkage

- [u64tohex](lib/conversion/README.md) — Armv8-A static and shared builds. 14283 guarded hexadecimal records per QEMU mode passed.
- [u64tobin](lib/conversion/README.md) — Armv8-A static and shared builds. 44590 guarded binary records per QEMU mode passed.
- [writestring](lib/static/README.md) — Armv8-A archive and DSO, exact greeting and EBADF under QEMU.
- [Static archive client](examples/libraries/static-library/README.md) — self-contained Armv8-A PIE, greeting and failed output tested in QEMU.
- [Dynamic library](examples/libraries/dynamic-library/README.md) — Armv8-A PIE and DSO. Copy and redirect identity probes passed in QEMU.
- [Shared data](lib/shared/README.md) — Armv8-A DSO, default and symbolic binding passed QEMU fixture checks. Target GLib missing.
- [Combined library client](examples/libraries/libexample/README.md) — Armv8-A PIE, both bindings passed QEMU with a GLib variable fixture. System GLib missing.

## Integer math and arrays

- [Signed bounds](examples/math/minmax/README.md) — Armv8-A PIE, silent exit and 12 QEMU scans per mode.
- [decimal128](lib/math/README.md) — variable-width Armv8-A four-limb conversion, 1014 QEMU records per mode.
- [Recursive factorial](examples/math/facrecursive/README.md) — Armv8-A PIE, four QEMU builds passed 0 through 20, usage, timing format and output failure.
- [Recursive Fibonacci](examples/math/fibrecursive/README.md) — Armv8-A PIE, four QEMU builds passed 0 through 30, entry at 50, usage and output failure.
- [Iterative Fibonacci](examples/math/fibiterative/README.md) — Armv8-A PIE, four QEMU builds passed 187 terms, timing, borrow and failed writes.
- [Gregorian Easter](examples/math/easter/README.md) — Armv8-A PIE, 1418 dates per QEMU mode passed.
- [Quadratic CGI](examples/math/quadraticequations/README.md) — Armv8-A dynamic and static PIE, four QEMU suites with exact fractions.
- [AddArrays](lib/math/addarrays/README.md) — Armv8-A FP and NEON, 300 guarded QEMU calls per selection. Optional cross C++ driver missing.
- [gpr_addarrays](examples/math/addarrays-gpr/README.md) — Add 64-bit integers modulo 2^64 with general registers.
- [scalar_addarrays](examples/math/addarrays-scalar/README.md) — Add binary32 elements directly with scalar FADD. The caller controls rounding through FPCR.
- [fpu_addarrays](examples/math/addarrays-fpu/README.md) — Widen binary32 to binary64 before addition and narrow once on store. Arm has no x87 stack or 80-bit format. This preserves the wider intermediate lesson without reproducing x87 exceptions.
- [sse_addarrays](examples/math/addarrays-sse/README.md) — Add 4 binary32 values using 1 NEON register per input. Keep all buffers 16-byte aligned.
- [avx_addarrays](examples/math/addarrays-avx/README.md) — Add 8 binary32 values using 2 NEON registers per input. Normal memory may be unaligned.
- [avx2_addarrays](examples/math/addarrays-avx2/README.md) — Add 8 integers modulo 2^32 using 2 NEON registers per input. Normal memory may be unaligned.
- [avx512_addarrays](examples/math/addarrays-avx512/README.md) — Add 16 binary32 values using 4 NEON registers per input. Normal memory may be unaligned.
- [Threaded addition](examples/math/addarrays-multithread/README.md) — pthread partitioning, paired NEON broadcast and scalar tails.

## Time, system calls and terminal exercises

- [Calendar library](lib/time/README.md) — common-year lengths, periods, March numbering, weekends, binary and decimal leap tests.
- [System library](lib/system/README.md) — IPC keys, page alignment and whole-second delay.
- [Five-second delay](examples/tui/basics/sleep/README.md) — standalone messages around a raw nanosleep.
- [hello](examples/tui/hello/README.md) — Write a greeting with direct Linux syscalls.
- [hello-functions](examples/tui/hello-functions/README.md) — Call print across object files.
- [hello-main](examples/tui/hello-main/README.md) — Return from assembly main.
- [cmake-hello](examples/tui/cmake-hello/README.md) — Build a Linux PIE with CMake and direct binutils.
- [Window size](examples/tui/winsize/README.md) — two decimal algorithms and stdout ioctl.
- [Terminal detection](examples/tui/isatty/README.md) — private PTY checks passed, target GTK 3 and GObject missing, window unrun.
- [Bounded echo](examples/tui/inputdemo/README.md) — two prompts and overflow strategies.
- [waitforenterkeypress](examples/tui/waitforenterkeypress/README.md) — byte and chunk reads with termios restoration.
- [waitforkeypress](examples/tui/waitforkeypress/README.md) — byte and chunk reads with termios restoration.
- [Key filter](examples/tui/keyfilter/README.md) — Escape and rolling QUIT with two hex formatters.
- [Environment output](examples/tui/printenv/README.md) — byte and span writers, synthetic environments only.
- [Bytewise file reader](examples/tui/readfile/README.md) — rotate and carry errno formatters.
- [Directory fields](examples/tui/dirinfo/README.md) — mixed radix and rotated fixed-width output.
- [Palindrome](examples/tui/palindrome/README.md) — two string scans with assembly carry results.
- [Scalar bit operations](lib/math/README.md) — population, leading zeros by propagation and signed rotations.
- [Rotation demonstrations](examples/tui/rotatebits/README.md) — signed fields and significant words.
- [Byte shuffles](lib/math/README.md) — Fisher-Yates, Sattolo and recursive midpoint swaps.
- [Unsigned byte arrays](lib/io/README.md) — padded decimal output with optional row wrapping.
- [Deal cards](examples/tui/dealcards/README.md) — duplicate rejection and three shuffles with live or fixed samples.
- [UUID formatting](examples/tui/uuid/README.md) — template or scatter output with repeatable values.
- [Processor identification](examples/tui/cpuid/README.md) — HWCAP_CPUID and MIDR implementer, two output approaches.
- [Three sine cycles](examples/tui/biorhythm/README.md) — Gregorian dates and rounded binary64 percentages.

## String transformations and number formats

- [In-place ASCII case](lib/strings/README.md) — 16 legacy, scalar, branch and NEON entries.
- [BCD to ASCII](lib/conversion/README.md) — five archive and seven fixed-width scalar or NEON entries.
- [BCD to binary](lib/conversion/README.md) — six widths through 128 bits, scalar and NEON reduction.
- [Reverse double dabble](lib/conversion/README.md) — five archive decoders and separate nibble adjustment.
- [bin2bcdP_big](lib/conversion/README.md#variable-size-packed-conversion) converts x0 little-endian bytes at x1 into packed limbs at x2 using scalar double dabble.
- [bin2bcdP_uint4/8/16/64 and bin2bcdP_dword](lib/conversion/README.md#fixed-width-packed-conversion) convert unsigned x0 to packed digits in x0 or x1:x0.
- [bin2bcdU_uint4/8/16/32/64 and bin2bcd_uint8_unpacked](lib/conversion/README.md#unpacked-conversion) expand packed results into digit bytes, units first.
- [bin2bcd_uint family](lib/conversion/README.md#reciprocal-and-alternate-digit-extraction) includes scalar decimal extraction, byte variants and ASIMD halfword remainders with broadcast or table constants.
- [Archive bin2bcd rotations](lib/conversion/README.md#archive-forward-rotations) return packed or unpacked digits at five widths, including an indirect twenty-byte result.
- [fpubcdtohex and fpuhextobcd](lib/conversion/README.md#signed-x87-decimal-interchange) exchange signed integers and ten-byte decimal buffers using integer arithmetic.
- [Archive bin2hexascii](lib/conversion/README.md#archive-hexadecimal) covers five integer widths and selectable scalar, ASIMD and chaos demo output conventions.
- [bin2hexascii and bin2hex](lib/conversion/README.md#uppercase-hexadecimal-fields) provide register, planar and interleaved uppercase hexadecimal output.

## Check digits

- [modulo97.checkLength, parseNumber, calculate and check](lib/modulo97/README.md) return a value and error in x0 and x1 with carry, including the capitalized basics aliases.
- [mod97template](examples/validation/mod97template/README.md) demonstrates the reusable four-digit checksum command with archive and basics aliases.
- [bebankacc](examples/validation/bebankacc/README.md) demonstrates the historical Belgian bank account number checksum with synthetic digits.
- [bedrvrlic](examples/validation/bedrvrlic/README.md) demonstrates the historical Belgian drivers license checksum with synthetic digits.
- [beidcard](examples/validation/beidcard/README.md) demonstrates the historical Belgian ID card checksum with synthetic digits.
- [berrn](examples/validation/berrn/README.md) demonstrates the historical Belgian Rijksregister number checksum with synthetic digits.
- [besiscard](examples/validation/besiscard/README.md) demonstrates the historical Belgian SIS card number checksum with synthetic digits.
- [bevatnr](examples/validation/bevatnr/README.md) demonstrates the historical Belgian VAT number checksum with synthetic digits.
- [structmsg](examples/validation/structmsg/README.md) demonstrates the historical Structured message checksum with synthetic digits.

## Network protocols and VAT fixtures

- [local_address, local_connect and send_request](lib/networking/README.md) build IPv4 loopback addresses, connect to local fixtures and transfer binary requests.
- [httpsocket](examples/networking/httpsocket/README.md) streams a local HTTP reply with a 10,240-byte static buffer.
- [socket](examples/networking/socket/README.md) streams local response bytes with a 100-byte static buffer.
- [sockettest](examples/networking/sockettest/README.md) streams local response bytes with a 1000-byte static buffer.
- [httpclient](examples/networking/httpclient/README.md) uses a 4 KiB heap buffer, a receive timeout and quiet or verbose output.
- [viesvatchecker](examples/validation/viesvatchecker/README.md) uses synthetic loopback fixtures for POST framing, 1000-byte boundaries and refusal.
- [vatchecker](examples/validation/vatchecker/README.md) uses synthetic loopback fixtures for GET framing, 1 MiB boundary, overflow and write errors.
- [vatchecker-cgi](examples/validation/vatchecker-cgi/README.md) uses synthetic loopback fixtures for CGI POST validation, guarded connection and JSON body forwarding.
- [ipv4_parse, IP2Hex, ipv4_reverse, htond and ntohd](lib/networking/README.md#ipv4-text-and-byte-order) parse dotted decimal strings and reverse a 32-bit value.
- [ip2hex](examples/networking/ip2hex/README.md) prints both byte orders using a rotating hexadecimal formatter.
- [ftpsocket](examples/networking/ftpsocket/README.md) exchanges nine fixed FTP control lines with a disposable loopback fixture.
- [httpserver](examples/networking/httpserver/README.md) serves the archive and basics forms with one child per loopback connection.
- [sslsocket](examples/networking/sslsocket/README.md) has offline BIO file tests only until target OpenSSL 3 is available.

## Mouse input

- [gpm_mouse_client](examples/mouse/gpm_mouse_client/README.md) covers signed extremes, keyboard echo and fragmented events with a private Unix stream.
- [gpm_mouse_modifiers](examples/mouse/gpm_mouse_modifiers/README.md) covers 128 modifier and button combinations with a private Unix stream.
- [gpm_ncurses_menu](examples/mouse/gpm_ncurses_menu/README.md) covers menu highlights, choice edges, Exit and cursor restoration with a private Unix stream.
- [gpm_roi_windows](examples/mouse/gpm_roi_windows/README.md) covers four regions, borders, gaps, button priority and cursor restoration with a private Unix stream.

## Bit objects

- [BITGet, BITSet, BITReset, BITInvert and BITLoad](lib/oop/README.md) dispatch by method slot with optional change and state callbacks.
- [bits](examples/oop/bits/README.md) checks independent bit states and callback ordering.
- [databus](examples/oop/databus/README.md) composes eight bit objects and exercises optional lane callbacks.

## Random number demonstrations

- [liblcg](lib/random/liblcg/README.md) provides init_entropy and get_random_number with low or full multiplication.
- [libchaos](lib/random/libchaos/README.md) provides a no-op init_entropy and constant get_random_number.
- [generator_template](lib/random/generator_template/README.md) exposes init_entropy, _do_math and four typed sample getters.
- [chaos_demo](examples/random/chaos_demo/README.md) prints two provider samples with selectable ASIMD register preservation.
- [congruentialrng](examples/random/congruentialrng/README.md) prints 255 draws and nine independently checked counts.
- [xorshift](examples/random/xorshift/README.md) prints 255 draws and nine independently checked counts.
- [mt19937-32](examples/random/mt19937-32/README.md) retains the masked 31-bit sequence and two backwards formatters.
- [mt19937-64](examples/random/mt19937-64/README.md) retains separate archive and timed twist schedules with four seed selections.

## PC firmware examples (NOT_APPLICABLE)

- [bootloader16](../x86_64/non-pie/bootloader16/README.md) — The MikeOS FAT12 loader and greeting kernel require 16-bit PC BIOS disk and teletype interrupts and a segmented jump to 2000:0000. AArch64 has no such execution mode.
- [bootloader64](../x86_64/non-pie/bootloader64/README.md) — The direct real-to-long-mode transition teaches EFLAGS.ID, CPUID, GDT selectors, EFER and VGA text memory. Arm exception levels do not implement this transition.
- [bootcd](../x86_64/non-pie/bootcd/README.md) — The Agguro and Phoenix El Torito entries load PC BIOS code. INT 13h, VBE bank switching and segmented far returns into the kernel from SHELL or PEM1/2/3 have no AArch64 firmware contract.

## Handwritten executable images
- [elf64header](non-pie/elf64header/README.md) constructs sectionless ELF64 with one or two SVC sites.

## Memory operations

- [memory](lib/memory/README.md) provides _memcpy and memcpy_ext, memcpy_merge and memcpy_tbl with guarded QEMU tests.
- [_memmove, memmove_ext, memmove_merge and memmove_tbl](lib/memory/README.md) handle overlapping spans. Guarded QEMU comparisons passed.
- [_memset, memset_neon and memset_stream](lib/memory/README.md) repeat the low byte. Guarded QEMU comparisons passed.

## Fixed instruction demonstrations

- [smc_example1](examples/system/smc_example1/README.md) prints two greetings using relative and literal addresses.
- [smc_example4](examples/system/smc_example4/README.md) return from a fixed greeting through x19.
- [smc_example2](examples/system/smc_example2/README.md) keep four increments and replace the repeat site with exit.
- [smc_example3](examples/system/smc_example3/README.md) compare both passes through the shortened counter.
