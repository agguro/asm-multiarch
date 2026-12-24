# RISC-V 64 catalog

See [build prerequisites](README.md) and [mapping](sources.tsv).
The retired qmake generator and historical exclusions remain out of scope.
Active Bluetooth inquiry is OWNER_IMPLEMENTATION_PENDING and all inquiry
testing remains NOT_RUN / OWNER_TEST_PENDING.

Use each README for the API, prerequisites and tested selections.
The [ledger](../PROGRESS.tsv) records unexecuted integrations separately.
See [non-PIE coverage](README.md#historical-non-pie-groups) for PC firmware.

## Reusable routines

- [algorithms](lib/algorithms/README.md) exports solve_sudoku for 81 writable cells and passed guarded rollback checks.
- [bluetooth](lib/bluetooth/README.md) exports parse_bdaddr and format_bdaddr for synthetic octets.
- [cgi](lib/cgi/README.md) provides cgi_lookup and cgi_read_post with bounded request checks.
- [Unsigned formatters and decimal and hexadecimal conversions](lib/conversion/README.md)
  - u64toa, u64tohex, u64tobin and bin2bcdP_big use caller-provided spans.
  - bcd2ascii_uintN and bcd2bin_uintN expand packed digits.
  - bin2bcdP, bin2bcdU and bin2bcd families encode digits or individual lanes.
  - bin2hexascii and bin2hex offer scalar, planar and interleaved results.
  - Legacy entry points preserve rotations, signed x87 memory formats and alternate digit order.
- [ecc](lib/ecc/README.md) Compute parity, check received bits and encode Hamming words.
- [io](lib/io/README.md) provides print, write_span, write_string_bytes, print_stringz and read_exact with private pipe checks. print_uint8array formats wrapped decimal fields.
- [ipc](lib/ipc/README.md) provides wait_child, ipc_key, decimal_line and install_signal.
- [math](lib/math/README.md) exports nlz_bisect and rotateLeft with 677 size checks per build. Also popcount, nlz, srol, sror and xorshift_step. Includes Fisher-Yates, Sattolo and merge shuffles. decimal128 uses four-limb division.
- [addarrays](lib/math/addarrays/README.md) AddArrays computes eight aligned binary32 sums.
- [memory](lib/memory/README.md) Copy, move and fill with _memcpy, _memmove, _memset and optional vector strategies.
- [modulo97](lib/modulo97/README.md) Use modulo97.checkLength, parseNumber, calculate and check with both capitalizations.
- [networking](lib/networking/README.md) Build loopback addresses with local_address, local_connect and send_request. Parse and reverse IPv4 words with ipv4_parse (IP2Hex) and ipv4_reverse (htond, ntohd).
- [oop](lib/oop/README.md) Dispatch BITGet, BITSet, BITReset, BITLoad and BITInvert through writable method tables.
- [qchar](lib/qchar/README.md) Read unaligned UTF-16LE units and return the sample letter G.
- [generator_template](lib/random/generator_template/README.md) Use init_entropy and replaceable _do_math with get_random_int32, get_random_int64, get_random_float32 and get_random_float64.
- [libchaos](lib/random/libchaos/README.md) Demonstrate init_entropy and get_random_number with a constant provider.
- [liblcg](lib/random/liblcg/README.md) Seed with init_entropy and return high words with get_random_number.
- [sayhello](lib/sayhello/README.md) Return the original read-only UTF-16LE greeting.
- [shared](lib/shared/README.md) Access exported and local strings and verify GLib version relocations.
- [static](lib/static/README.md) Call writestring through archive and DSO links.
- [strings](lib/strings/README.md) exports strlen, strlen32, _strlen and optional strlen_vector with guarded QEMU tests. Also toupper, tolower and switchcase in legacy, scalar and optional V forms. See also palindrome_check and Palindrome.check.
- [system](lib/system/README.md) adapts _start to a returning assembly main. Also ftok, pagesize and sleep.
- [time](lib/time/README.md) Compute Gregorian month lengths, periods, shifted months, weekends and binary or packed leap years.

## Algorithms

- [bubblesort](examples/algorithms/bubblesort/README.md) exports bubble_sort with three selectable pass bounds.
- [josephus](examples/algorithms/josephus/README.md) exposes survivor 5 in a0 in both QEMU traces.
- [sudoku_solver](examples/algorithms/sudoku_solver/README.md) renders a puzzle and its first solution.

## Bindings

- [libpyfunctions](examples/bindings/libpyfunctions/README.md) exports square for ctypes with a QEMU assembly caller.

## Bluetooth

- [l2cap-client](examples/bluetooth/l2cap-client/README.md) checks PSM 0x1001 with a private sequenced-packet listener.
- [rfcomm_client](examples/bluetooth/rfcomm_client/README.md) checks the ten-byte endpoint and stream greeting.
- [rfcomm_server](examples/bluetooth/rfcomm_server/README.md) prints a synthetic peer and brackets one read.
- [set_flush_timeout](examples/bluetooth/set_flush_timeout/README.md) checks an existing-link timeout with a local controller fixture.

## CGI

- [cgiroot](examples/cgi/cgiroot/README.md) writes the working directory including the terminator.
- [cookies](examples/cgi/cookies/README.md) returns four synthetic cookies.
- [downloaddata](examples/cgi/downloaddata/README.md) returns the linked code bytes as a data attachment.
- [downloadfile](examples/cgi/downloadfile/README.md) checks and sends a fixed regular PNG.
- [hexdump](examples/cgi/hexdump/README.md) renders 32-column character and hex panels.
- [jsonobject](examples/cgi/jsonobject/README.md) returns numeric value or avalue fields.
- [parsejsonobject](examples/cgi/parsejsonobject/README.md) encodes ordered pairs with bounded JSON escaping.
- [postrequest](examples/cgi/postrequest/README.md) renders raw and split form fields.
- [querystring](examples/cgi/querystring/README.md) distinguishes an empty query from an absent key.
- [rawpostdata](examples/cgi/rawpostdata/README.md) renders packed hex pairs in 16-column rows.
- [webvars](examples/cgi/webvars/README.md) renders environment spans or a table with output escaping.

## Compression

- [unzip](examples/compression/unzip/README.md) extracts trusted synthetic inputs via host unzip.
- [unzip_docx_hack](examples/compression/unzip_docx_hack/README.md) extracts trusted synthetic inputs via host unzip.
- [zip](examples/compression/zip/README.md) checks archive arguments and missing zip status.
- [zip_docx_hack](examples/compression/zip_docx_hack/README.md) checks archive arguments and missing zip status.

## Conversion

- [bcd2bin](examples/conversion/bcd2bin/README.md) exports Bcd2bin using reverse double dabble.
- [bin2bcd](examples/conversion/bin2bcd/README.md) exports Bin2bcd using add-three correction.
- [bits128tobinary](examples/conversion/bits128tobinary/README.md) exports Bits128ToBinary for full-width output.
- [bits128todecimal](examples/conversion/bits128todecimal/README.md) exports Bits128ToDecimal for full-width output.
- [bits128tohexadecimal](examples/conversion/bits128tohexadecimal/README.md) exports Bits128ToHexadecimal for full-width output.
- [bits128tooctal](examples/conversion/bits128tooctal/README.md) exports Bits128ToOctal for full-width output.
- [rotatenbitsleft](examples/conversion/rotatenbitsleft/README.md) Rotate significant bits through the Josephus routine.

## Database

- [mysqlclientinfo](examples/database/mysqlclientinfo/README.md) Report the MySQL client version from process entry.
- [mysqldatabase](examples/database/mysqldatabase/README.md) Stream database names and handle SQL NULL.
- [mysqlserverinfo](examples/database/mysqlserverinfo/README.md) Report the server version with explicit session cleanup.
- [mysqluuid](examples/database/mysqluuid/README.md) Fetch one UUID and release the unbuffered result.
- [mysqlversion](examples/database/mysqlversion/README.md) Return the MySQL version reporter status through main.
- [sqlite-opendatabase](examples/database/sqlite-opendatabase/README.md) Open SQLite and diagnose failures before releasing the handle.

## Error detection and correction

- [calculateparity](examples/ecc/calculateparity/README.md) Show quadword parity after six XOR folds.
- [checkparitybit](examples/ecc/checkparitybit/README.md) Verify low and high parity bits with both conventions.
- [hammingcode](examples/ecc/hammingcode/README.md) Show seven and eight bit Hamming codewords.

## GLib

- [hash](examples/glib/hash/README.md) Replace values by pointer identity and traverse the GLib hash table.
- [list](examples/glib/list/README.md) Find, reverse and sort a singly linked list.
- [tree](examples/glib/tree/README.md) Traverse four ordered GLib tree nodes.

## Graphical interfaces

- [aboutbox](examples/gui/aboutbox/README.md) Compare reusable and fresh About dialogs.
- [appiconmemory](examples/gui/appiconmemory/README.md) Reuse an embedded icon as a window child.
- [applicationicon](examples/gui/applicationicon/README.md) Load an optional window icon from a path.
- [centeredwindow](examples/gui/centeredwindow/README.md) Pass process arguments to GTK and center a window.
- [colorselection](examples/gui/colorselection/README.md) Apply a foreground color to the sample label on OK.
- [disconncallback](examples/gui/disconncallback/README.md) Connect and disconnect a click handler by its full 64-bit ID.
- [dragndrop](examples/gui/dragndrop/README.md) Handle left press events and truncate root coordinates.
- [entersignal](examples/gui/entersignal/README.md) Change window CSS as the pointer crosses a button.
- [eventssignals](examples/gui/eventssignals/README.md) Print one line per button activation.
- [fontselection](examples/gui/fontselection/README.md) Apply a font selection with or without closing the dialog.
- [gtk3-window](examples/gui/gtk3-window/README.md) Build a two-object GtkApplication directly or with Automake.
- [gtkalignment](examples/gui/gtkalignment/README.md) Anchor buttons with nested alignment widgets.
- [gtkbutton](examples/gui/gtkbutton/README.md) Close the icon-bearing window with a Quit button.
- [gtkcheckbutton](examples/gui/gtkcheckbutton/README.md) Toggle the parent title with a check button.
- [gtkcombobox](examples/gui/gtkcombobox/README.md) Show a selected Linux distribution below a six-item selector.
- [gtkentry](examples/gui/gtkentry/README.md) Mirror entry edits in a live preview label.
- [gtkfixed](examples/gui/gtkfixed/README.md) Place three buttons at fixed offsets inside a centered window.
- [gtkframe](examples/gui/gtkframe/README.md) Compare four frame shadows in a homogeneous GTK table.
- [gtkiconview](examples/gui/gtkiconview/README.md) Scale four distribution icons in a scrollable grid.
- [gtkmarkuplabel](examples/gui/gtkmarkuplabel/README.md) Center a multiline GTK label with nested markup.
- [gtkseparators](examples/gui/gtkseparators/README.md) Separate two wrapping labels with a padded horizontal rule.
- [gtkstatusbar](examples/gui/gtkstatusbar/README.md) Format clicked labels and suppress truncation.
- [gtktable](examples/gui/gtktable/README.md) Place calculator buttons by quotient and remainder.
- [gtkvbox](examples/gui/gtkvbox/README.md) Set the window title from any of five buttons.
- [imagemenu](examples/gui/imagemenu/README.md) Open File with Alt+F and exit with Ctrl+Q or Quit.
- [inc-dec](examples/gui/inc-dec/README.md) Update a signed 64-bit counter and handle wraparound.
- [move-event](examples/gui/move-event/README.md) Display signed coordinates and dimensions in the title.
- [msgdialogs](examples/gui/msgdialogs/README.md) Open four message types from a button table.
- [simplemenu](examples/gui/simplemenu/README.md) Exit a simple GTK application from File > Quit.
- [simplewindow](examples/gui/simplewindow/README.md) Show a titled top-level window with GTK defaults.
- [statusbar](examples/gui/statusbar/README.md) Show and hide a status bar from a View menu.
- [timer](examples/gui/timer/README.md) Gate a repeating timer with a checkbox.
- [toolbar](examples/gui/toolbar/README.md) Arrange stock actions in an icon-only toolbar.
- [undoredo](examples/gui/undoredo/README.md) Update toolbar sensitivity across Undo and Redo transitions.
- [windows](examples/gui/windows/README.md) Combine a read-only text view with four sidebar buttons.
- [x11hello](examples/gui/x11hello/README.md) Draw on each exposure and exit on a key press.
- [x11info](examples/gui/x11info/README.md) Report the default Xlib screen and root depth.

## Processes, signals and IPC

- [exeapp1](examples/ipc/exeapp1/README.md) Launch a sibling with empty or named argv.
- [exeapp2](examples/ipc/exeapp2/README.md) Trace a sibling reading hello and world from argv.
- [exeapp3](examples/ipc/exeapp3/README.md) Pass one environment entry to a local Bash script.
- [exeapp4](examples/ipc/exeapp4/README.md) Inspect two historical browser launch vectors offline.
- [extxterm](examples/ipc/extxterm/README.md) Redirect standard error via a private FIFO and PTY.
- [fifo](examples/ipc/fifo/README.md) Exchange counted chunks through a named pipe.
- [forkdemo](examples/ipc/forkdemo/README.md) Animate three independent processes and reap both children.
- [forkprimer](examples/ipc/forkprimer/README.md) Exchange parent and child PIDs and report the child exit status.
- [hello](examples/ipc/hello/README.md) Print the greeting for the sibling launcher.
- [lockdemo](examples/ipc/lockdemo/README.md) Coordinate concurrent readers and exclusive writers.
- [notify](examples/ipc/notify/README.md) Check a notification payload and cleanup with a private library.
- [pipedemo1](examples/ipc/pipedemo1/README.md) Exchange three eight-byte records through one anonymous pipe.
- [pipedemo2](examples/ipc/pipedemo2/README.md) Send three numbered greetings from a child to its parent.
- [pipedemo3](examples/ipc/pipedemo3/README.md) Display a paragraph in plain or counted pipe reads.
- [pipedemo4](examples/ipc/pipedemo4/README.md) Report pipe descriptors with writev or sequential writes.
- [pipedemo5](examples/ipc/pipedemo5/README.md) Send a sentence across a fork and check the writer’s exit status.
- [pipedemo6](examples/ipc/pipedemo6/README.md) Acknowledge a stream or supervise a two-command pipeline.
- [queues](examples/ipc/queues/README.md) Exchange bounded messages through a System V queue.
- [semaphores](examples/ipc/semaphores/README.md) Coordinate semaphore ownership and terminal restoration.
- [sigfpe](examples/ipc/sigfpe/README.md) Handle an explicit SIGFPE at a zero divisor and optionally retry.
- [sigint](examples/ipc/sigint/README.md) Restart line input after SIGINT.
- [sigusr](examples/ipc/sigusr/README.md) Observe stop, continue and SIGUSR1 on one process.
- [threads](examples/ipc/threads/README.md) Share an atomic line budget among three Linux threads.

## Libraries

- [dynamic-library](examples/libraries/dynamic-library/README.md) Compare slot redirection and snapshots through a shared object.
- [libexample](examples/libraries/libexample/README.md) Link a static greeting and shared data with lazy or immediate binding.
- [static-library](examples/libraries/static-library/README.md) Link WriteString and Exit without a loader.

## Math

- [addarrays-avx](examples/math/addarrays-avx/README.md) Exercise avx_addarrays with both exact aliases.
- [addarrays-avx2](examples/math/addarrays-avx2/README.md) Exercise avx2_addarrays with both exact aliases.
- [addarrays-avx512](examples/math/addarrays-avx512/README.md) Exercise avx512_addarrays with both exact aliases.
- [addarrays-fpu](examples/math/addarrays-fpu/README.md) Exercise fpu_addarrays with both exact aliases.
- [addarrays-gpr](examples/math/addarrays-gpr/README.md) Exercise gpr_addarrays with both exact aliases.
- [addarrays-multithread](examples/math/addarrays-multithread/README.md) Partition a million binary32 additions among POSIX threads.
- [addarrays-scalar](examples/math/addarrays-scalar/README.md) Exercise scalar_addarrays with both exact aliases.
- [addarrays-sse](examples/math/addarrays-sse/README.md) Exercise sse_addarrays with both exact aliases.
- [easter](examples/math/easter/README.md) Calculate Gregorian Easter by the epact method.
- [facrecursive](examples/math/facrecursive/README.md) Time recursive factorial with four-limb formatting.
- [fibiterative](examples/math/fibiterative/README.md) Print all unsigned 128-bit Fibonacci numbers and elapsed time.
- [fibrecursive](examples/math/fibrecursive/README.md) Time recursive Fibonacci with a separate argument-boundary probe.
- [minmax](examples/math/minmax/README.md) Scan signed halfwords and inspect static result slots.
- [quadraticequations](examples/math/quadraticequations/README.md) Reconstruct quadratic equations offline with signed fraction objects.

## Mouse

- [gpm_mouse_client](examples/mouse/gpm_mouse_client/README.md) Poll keyboard input and signed mouse coordinates.
- [gpm_mouse_modifiers](examples/mouse/gpm_mouse_modifiers/README.md) Report held modifiers and mouse buttons.
- [gpm_ncurses_menu](examples/mouse/gpm_ncurses_menu/README.md) Render ANSI menu highlights and select labels.
- [gpm_roi_windows](examples/mouse/gpm_roi_windows/README.md) Route motion and button events across four ANSI regions.

## Networking

- [ftpsocket](examples/networking/ftpsocket/README.md) Demonstrate the fixed FTP control dialogue on loopback.
- [httpclient](examples/networking/httpclient/README.md) Read binary loopback replies in 4096-byte blocks.
- [httpserver](examples/networking/httpserver/README.md) Serve two historical forms on loopback with one process per client.
- [httpsocket](examples/networking/httpsocket/README.md) Stream a fixed HTTP fixture over loopback.
- [ip2hex](examples/networking/ip2hex/README.md) Display both IPv4 byte orders.
- [socket](examples/networking/socket/README.md) Read binary loopback replies in 100-byte blocks.
- [sockettest](examples/networking/sockettest/README.md) Read binary loopback replies in 1000-byte blocks.
- [sslsocket](examples/networking/sslsocket/README.md) Test BIO transfers offline, target OpenSSL 3 unavailable.

## Handwritten ELF

- [elf64header](non-pie/elf64header/README.md) Build two 170-byte sectionless ET_EXEC layouts.

## Objects and callbacks

- [bits](examples/oop/bits/README.md) Check notifications from two independent objects.
- [databus](examples/oop/databus/README.md) Compose eight bit objects with selectable callback coverage.

## Simulation generators

- [chaos_demo](examples/random/chaos_demo/README.md) Compare two providers using chaos_run and vector hexadecimal display.
- [congruentialrng](examples/random/congruentialrng/README.md) Report 255 congruentialrng draws in nine bins.
- [mt19937-32](examples/random/mt19937-32/README.md) Time the historical masked double-twist stream.
- [mt19937-64](examples/random/mt19937-64/README.md) Compare array, fallback and timed streams.
- [xorshift](examples/random/xorshift/README.md) Report 255 xorshift draws in nine bins.

## Fixed instruction demonstrations

- [smc_example1](examples/system/smc_example1/README.md) Compare inline greetings and pointer literals.
- [smc_example2](examples/system/smc_example2/README.md) Show four increments and a single notice.
- [smc_example3](examples/system/smc_example3/README.md) Observe two passes through a fixed counter.
- [smc_example4](examples/system/smc_example4/README.md) Return from a greeting through an explicit continuation.

## Terminal examples

- [arguments](examples/tui/arguments/README.md) Compare two argument-count and output conventions.
- [sleep](examples/tui/basics/sleep/README.md) Measure a five-second sleep.
- [biorhythm](examples/tui/biorhythm/README.md) Evaluate illustrative sine cycles for synthetic dates.
- [cmake-hello](examples/tui/cmake-hello/README.md) builds a direct syscall greeting using Make and CMake.
- [cpuid](examples/tui/cpuid/README.md) Identify the guest ISA subset from AT_HWCAP.
- [cwd](examples/tui/cwd/README.md) compares archive and subtree working directory output.
- [dealcards](examples/tui/dealcards/README.md) Compare duplicate rejection and three shuffles.
- [dirinfo](examples/tui/dirinfo/README.md) Decode directory batches with two type tables.
- [hello](examples/tui/hello/README.md) writes either historical greeting using Linux ecall.
- [hello-functions](examples/tui/hello-functions/README.md) calls print from a separate object under direct and Automake builds.
- [hello-main](examples/tui/hello-main/README.md) returns a greeting status from main.
- [inputdemo](examples/tui/inputdemo/README.md) Echo 15 bytes and drain the rest of the line.
- [isatty](examples/tui/isatty/README.md) Classify terminal input, GTK 3 window unavailable.
- [keyfilter](examples/tui/keyfilter/README.md) Display hexadecimal input through ESC or QUIT.
- [palindrome](examples/tui/palindrome/README.md) Compare mirrored bytes using two length scans.
- [printenv](examples/tui/printenv/README.md) Select environment values with byte or string writes.
- [readfile](examples/tui/readfile/README.md) Copy a sized file and format errno by carry or rotation.
- [rotatebits](examples/tui/rotatebits/README.md) Compare significant-bit and signed-field rotations.
- [uuid](examples/tui/uuid/README.md) Format counter samples into five hexadecimal groups.
- [waitforenterkeypress](examples/tui/waitforenterkeypress/README.md) Wait for Enter and restore terminal settings.
- [waitforkeypress](examples/tui/waitforkeypress/README.md) Wait for any byte and restore terminal settings.
- [winsize](examples/tui/winsize/README.md) Read window dimensions from stdout.

## Validation

- [bebankacc](examples/validation/bebankacc/README.md) Check the historical bank account checksum on synthetic digits.
- [bedrvrlic](examples/validation/bedrvrlic/README.md) Check the historical driving licence checksum on synthetic digits.
- [beidcard](examples/validation/beidcard/README.md) Check the historical ID card checksum on synthetic digits.
- [berrn](examples/validation/berrn/README.md) Check the historical national register checksum on synthetic digits.
- [besiscard](examples/validation/besiscard/README.md) Check the historical SIS card checksum on synthetic digits.
- [bevatnr](examples/validation/bevatnr/README.md) Check the historical VAT checksum on synthetic digits.
- [mod97template](examples/validation/mod97template/README.md) Instantiate a four-digit raw checksum.
- [structmsg](examples/validation/structmsg/README.md) Check the historical structured message checksum on synthetic digits.
- [vatchecker](examples/validation/vatchecker/README.md) Capture a synthetic loopback GET via pipe2.
- [vatchecker-cgi](examples/validation/vatchecker-cgi/README.md) Parse a synthetic XX form and strip local HTTP headers.
- [viesvatchecker](examples/validation/viesvatchecker/README.md) Stream a synthetic loopback POST response.
