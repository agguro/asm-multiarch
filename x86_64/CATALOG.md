# Maintained x86-64 catalog

Only reviewed migrations are listed here. See [the source map](sources.tsv)
for pending and historical files. Build commands are relative to each example.

| Example or API | Requirements and contract | Verification |
|---|---|---|
| [Bubble sort](examples/algorithms/bubblesort/README.md) | Linux AMD64 PIE, full/shrinking/last-swap bounds, mixed/descending | Native test-all passed |
| [bubble_sort](examples/algorithms/bubblesort/sort.s) | SysV AMD64, signed stable in-place sort; RDI array, RSI count → RAX comparisons, RDX swaps. No dependencies; clobbers in header. | ABI, guards, edge vectors, all steps |
| [strlen, strlen_sse2](lib/strings/README.md) | AMD64 SysV, integer and SSE2 NUL search, RDI pointer → RAX bytes; no dependencies | Native guard-page harness passed |
| [strlen / _strlen (ELF32)](non-pie/legacy/strlen/README.md) | Linux i386 cdecl stack → EAX, scalar or SSE2. No CRT. | Native and qemu-i386 guard and ABI tests passed |
| [toupper, tolower, switchcase](lib/strings/README.md#in-place-ascii-case-family) | SysV AMD64, writable RDI string. Legacy, GPR, scalar branch (toggle), SSE2, AVX2, AVX-512BW; see API table for symbols, clobbers and include | Native normal/DWARF tests passed except AVX-512 (passed under Intel SDE SKX) |
| [u64toa, u64tohex, u64tobin](lib/conversion/README.md) | AMD64 assembly register API, unsigned decimal/hex/binary spans, no dependencies; LZCNT for binary auto only | Native normal/DWARF tests passed |
| [bcd2ascii_uint{4,8,16,32,64,128,256}](lib/conversion/README.md#packed-bcd-to-ascii) | Packed decimal to ASCII register values or planes; AMD64, AVX for 128 and AVX2 for 256; no dependencies | Native normal/DWARF tests passed |
| [bcd2bin_uint{4,8,16,32,64,128}](lib/conversion/README.md#packed-bcd-to-binary) | Packed decimal digits to unsigned integer, AMD64 register API; AVX2 for 128 only | Native normal/DWARF tests passed |
| [bin2bcdP_big](lib/conversion/README.md#variable-size-binary-to-packed-decimal) | AMD64, disjoint little-endian byte source and packed decimal limb destination, no dependencies | Native normal/DWARF tests passed |
| [bin2bcdP_uint{4,8,16,64}, bin2bcdP_dword](lib/conversion/README.md#fixed-width-packed-encoders) | AMD64 RDI to packed decimal in RAX or RDX:RAX, no dependencies | Native normal/DWARF tests passed |
| [bin2bcdU_uint{4,8,16,32,64}, bin2bcd_uint8_unpacked](lib/conversion/README.md#unpacked-encoders) | AMD64 units-first decimal bytes, calls packed encoders; see buffer conventions | Native normal/DWARF tests passed |
| [bin2bcd_uint{4,8,16,64}, bin2bcd_uint4.packed, bin2bcd_uint8.unpacked, bin2bcd_uint8_packed](lib/conversion/README.md#reciprocal-and-alternate-digit-extraction) | AMD64 alternate scalar encoders, no dependencies | Native normal/DWARF tests passed |
| [bin2bcd_uint{128,256} with optional _table](lib/conversion/README.md#reciprocal-and-alternate-digit-extraction) | SIMD units per word, AVX2 or AVX for 128 table | All word values passed in both builds |
| [bin2hexascii_uint{4,8,16,32,64}](lib/conversion/README.md#fixed-width-uppercase-hexadecimal) | AMD64 scalar fixed-width uppercase hex, distinct byte return order | Native normal/DWARF tests passed |
| [bin2hexascii_uint{128,256} with optional _table, bin2hex_uint{128,256}](lib/conversion/README.md#fixed-width-uppercase-hexadecimal) | Planar or interleaved uppercase hex, AVX2 or AVX for 128 table | All six variants passed natively |
| [print_stringz, print_uint8array, write_span](lib/io/README.md) | Linux AMD64 descriptor writes with lengths or wrap count, uses strlen and u64toa | Native pipe and error tests passed |
| [nlz, popcount, srol, sror](lib/math/README.md) | AMD64 register bit counters (POPCNT) and signed-window rotations (baseline) | Native normal/DWARF tests passed |
| [fisher_yates_shuffle, sattolo_shuffle, merge_shuffle](lib/math/README.md#byte-shuffle-demonstrations) | AMD64 RDI bytes and RSI count; user RDTSC or fixed test tick | Native permutations, cycles and fixed reference passed |
| [daysinmonth, daysinmonth_legacy, trimester, quadrimester, semester, shiftedmonth, easter_shifted_month, is_weekend](lib/time/README.md) | AMD64 RDI month or weekday → RAX, no dependencies | Native normal/DWARF tests; archive counterparts compared |
| [leapyear, is_leapyear, is_leapyear_bin, is_leapyear_packedbcd, is_leapyear_packedbcd_horner](lib/time/README.md) | AMD64 RDI binary or DI decimal year → RAX predicate | All four-digit years and binary extremes passed |
| [sleep](lib/system/README.md#whole-second-delay) | Linux AMD64 seconds in RDI → raw nanosleep status, time.inc | Native normal/DWARF tests including interruption passed |
| [pagesize](lib/system/README.md#mapping-alignment) | Linux AMD64 anonymous mapping alignment probe, mapping.inc | 128 native probes per build, unchanged maps |
| [ftok](lib/system/README.md#file-based-ipc-keys) | Linux AMD64 path and project ID → IPC key or -errno, file.inc | Native metadata and descriptor tests passed |
| [Five-second sleep](examples/tui/basics/sleep/README.md) | Linux AMD64 PIE, sleep and write_span | Native release/debug delay, output, error and Callgrind passed |
| [nibble/byte/word/dword/qword bcd2ascii](lib/conversion/README.md#archive-bcd-to-ascii) | AMD64 scratch-preserving register API, packed decimal to ASCII | Native normal/DWARF and NASM reference passed |
| [nibble/byte/word/dword/qword bcd2bin, nibblebcd2bin_adjust](lib/conversion/README.md#archive-reverse-double-dabble) | AMD64 RDI packed BCD to RAX, register preserving | Native normal/DWARF tests passed; archived nibble corrected |
| [nibble/byte/word/dword/qword bin2hexascii](lib/conversion/README.md#archive-branchless-hexadecimal) | Register-order uppercase hex, AMD64 or SSE4.1 for qword | Native normal/DWARF and NASM reference passed |
| [nibble/byte/word/dword/qword bin2bcd.packed and .unpacked](lib/conversion/README.md#archive-rotating-decimal-encoders) | AMD64 RDI input, up to three result registers | Native normal/DWARF tests passed |
| [fpuhextobcd, fpubcdtohex](lib/conversion/README.md#signed-x87-packed-decimal) | AMD64 x87 signed integer ↔ 18-digit packed decimal | Native normal/DWARF and NASM reference passed |
| [Josephus, rotateLeft and nlz_bisect](examples/algorithms/josephus/README.md) | Linux AMD64 debugger PIE, bisection and rotate through carry, write_span | 677 input pairs per build, GDB RAX=5 |
| [Sudoku solver and solve_sudoku](examples/algorithms/sudoku_solver/README.md) | Linux AMD64 recursive backtracking on 81 dwords, write_span for display | Native release/DWARF tests and NASM stdout match |
| [Arguments](examples/tui/arguments/README.md) | Linux AMD64 PIE, subtree or archive count and spacing, write_span and optional string/decimal helpers | Seven native cases per mode and variant |
| [cwd](examples/tui/cwd/README.md) | Linux AMD64 PIE, brk growth and raw versus string lengths | Native release/DWARF tests passed |
| [hello](examples/tui/hello/README.md) | Linux AMD64 PIE, direct write and exit | Native release/DWARF tests passed |
| [hello-functions](examples/tui/hello-functions/README.md) | Linux AMD64 PIE, two-object print API and write_span; optional Automake | Native release/DWARF tests passed |
| [cmake-hello](examples/tui/cmake-hello/README.md) | Linux AMD64 PIE, direct GNU binutils or CMake custom commands | Native release/DWARF tests passed |
| [hello-main](examples/tui/hello-main/README.md) | Linux AMD64 PIE, start_main and print | Native release/DWARF tests passed |
| [write_string_bytes](lib/io/README.md#byte-at-a-time-string-output) | AMD64 LODSB and write_span, EDI descriptor and RSI string | Native archive arguments and printenv variants passed |
| [printenv](examples/tui/printenv/README.md) | Linux AMD64 PIE, exact environment lookup and NUL separators | Native release/DWARF tests passed |
| [palindrome](examples/tui/palindrome/README.md) | Linux AMD64 PIE, CF predicate, LODSB or strlen | Native release/DWARF tests passed |
| [inputdemo](examples/tui/inputdemo/README.md) | Linux AMD64 PIE, bounded stdin echo and line draining | Native release/DWARF tests passed |
| [winsize](examples/tui/winsize/README.md) | Linux AMD64 PIE, terminal geometry via u64toa or DIVW | Native release/DWARF tests passed |
| [cpuid](examples/tui/cpuid/README.md) | Linux AMD64 PIE, CPUID ID-bit probes and vendor layouts | Native release/DWARF tests passed |
| [rotatebits](examples/tui/rotatebits/README.md) | Linux AMD64 PIE, signed field and significant-word rotations | Native release/DWARF tests passed |
| [xorshift_step](lib/math/README.md) | 64-bit 13/17/5 update | Native normal/DWARF tests passed |
| [uuid](examples/tui/uuid/README.md) | Linux AMD64 PIE, UUID-style writev and template output | Native release/DWARF tests passed |
| [readfile](examples/tui/readfile/README.md) | Linux AMD64 PIE, bytewise file reads with RCL and ROL errno formatting | Native release/DWARF tests passed |
| [waitforenterkeypress](examples/tui/waitforenterkeypress/README.md) | Wait for Enter, single-byte and five-byte reads | Native release/DWARF PTY and stream tests passed |
| [waitforkeypress](examples/tui/waitforkeypress/README.md) | Wait for any input byte, single-byte and five-byte reads | Native release/DWARF PTY and stream tests passed |
| [isatty](examples/tui/isatty/README.md) | TCGETS, TERM prefix and GTK 3 window | Native PTY, headless and Xvfb interaction tests passed |
| [keyfilter](examples/tui/keyfilter/README.md) | ESC packed hex and rolling QUIT branchless hex | Native release/DWARF PTY and stream tests passed |
| [dealcards](examples/tui/dealcards/README.md) | Rejection, Fisher-Yates, Sattolo and merge | Native fixed and live release/DWARF tests passed |
| [dirinfo](examples/tui/dirinfo/README.md) | Multi-batch getdents64, rotated hex and mixed radix | Native release/DWARF tests passed |
| [biorhythm](examples/tui/biorhythm/README.md) | Gregorian day count and three x87 sine waves | Native release/DWARF tests passed |
| [bcd2bin](examples/conversion/bcd2bin/README.md) | Bcd2bin, packed nibbles to binary using leading zero counts | Native release/DWARF, GDB and Callgrind passed |
| [bin2bcd](examples/conversion/bin2bcd/README.md) | Bin2bcd, binary to packed nibbles using leading zero counts | Native release/DWARF, GDB and Callgrind passed |
| [bits128tobinary](examples/conversion/bits128tobinary/README.md) | Bits128ToBinary, 128 ASCII digits | Native release/DWARF and Callgrind passed |
| [bits128todecimal](examples/conversion/bits128todecimal/README.md) | Bits128ToDecimal, 39 ASCII digits | Native release/DWARF and Callgrind passed |
| [bits128tohexadecimal](examples/conversion/bits128tohexadecimal/README.md) | Bits128ToHexadecimal, 32 ASCII digits | Native release/DWARF and Callgrind passed |
| [bits128tooctal](examples/conversion/bits128tooctal/README.md) | Bits128ToOctal, 43 ASCII digits | Native release/DWARF and Callgrind passed |
| [rotatenbitsleft](examples/conversion/rotatenbitsleft/README.md) | Rotatenbitsleft, Josephus carry rotation | Native release/DWARF, GDB and Callgrind passed |
| [hash](examples/glib/hash/README.md) | GLib hash table with pointer keys | Native release/DWARF and Memcheck passed |
| [list](examples/glib/list/README.md) | GLib singly linked list | Native release/DWARF and Memcheck passed |
| [tree](examples/glib/tree/README.md) | GLib balanced binary tree | Native release/DWARF and Memcheck passed |
| [simplewindow](examples/gui/simplewindow/README.md) | GTK 3, A simple window | Native release/DWARF Xvfb interaction passed |
| [centeredwindow](examples/gui/centeredwindow/README.md) | GTK 3, A centered window | Native release/DWARF Xvfb interaction passed |
| [gtk3-window](examples/gui/gtk3-window/README.md) | GtkApplication and mainWindow activation callback | Native Xvfb direct and Automake builds passed |
| [gtkbutton](examples/gui/gtkbutton/README.md) | Embedded GTK 3 icon and Quit button | Native release/DWARF Xvfb interaction passed |
| [appiconmemory](examples/gui/appiconmemory/README.md) | GTK 3 icon and centered image | Native Xvfb both variants, review PNG substitutes for missing archive asset |
| [applicationicon](examples/gui/applicationicon/README.md) | File-based GTK 3 icon with load diagnostics | Native release/DWARF Xvfb interaction passed |
| [gtkcheckbutton](examples/gui/gtkcheckbutton/README.md) | GTK 3 title toggling | Native release/DWARF Xvfb interaction passed |
| [gtkentry](examples/gui/gtkentry/README.md) | GTK 3 live entry preview | Native release/DWARF Xvfb interaction passed |
| [gtkcombobox](examples/gui/gtkcombobox/README.md) | GTK 3 selection preview | Native release/DWARF Xvfb interaction passed |
| [inc-dec](examples/gui/inc-dec/README.md) | GTK 3 shared counter | Native release/DWARF Xvfb interaction passed |
| [gtkfixed](examples/gui/gtkfixed/README.md) | GTK 3 fixed button placement | Native release/DWARF Xvfb interaction passed |
| [gtkalignment](examples/gui/gtkalignment/README.md) | GTK 3 nested alignment | Native release/DWARF Xvfb resize and interaction passed |
| [gtkframe](examples/gui/gtkframe/README.md) | GTK 3 frame shadows, FIRST=in or none | Native release/DWARF Xvfb resize passed |
| [gtkvbox](examples/gui/gtkvbox/README.md) | GTK 3 vertical button box | Native release/DWARF Xvfb title transitions passed |
| [gtktable](examples/gui/gtktable/README.md) | GTK 3 homogeneous keypad table | Native release/DWARF Xvfb geometry, corner buttons and close passed |
| [gtkseparators](examples/gui/gtkseparators/README.md) | GTK 3 wrapped labels and separator | Native release/DWARF Xvfb icon, rule width, padding, content and close passed |
| [gtkmarkuplabel](examples/gui/gtkmarkuplabel/README.md) | GTK 3 centered Pango markup | Native release/DWARF Xvfb icon, underline positions after resize and close passed |
| [gtkstatusbar](examples/gui/gtkstatusbar/README.md) | GTK 3 button messages on a status bar | Native release/DWARF Xvfb OK/APPLY/OK display transitions and close passed |
| [gtkiconview](examples/gui/gtkiconview/README.md) | GTK 3 scaled distribution icons | Native release/DWARF Xvfb resize, four selections, Home and close passed |
| [statusbar](examples/gui/statusbar/README.md) | GTK 3 View menu toggles a status bar | Native release/DWARF Xvfb menu activation, hide, restore and close passed |
| [disconncallback](examples/gui/disconncallback/README.md) | GTK 3 signal handler disconnection | Native release/DWARF Xvfb two disconnect/reconnect cycles, exact output and close passed |
| [entersignal](examples/gui/entersignal/README.md) | GTK 3 pointer crossing and CSS | Native release/DWARF Xvfb two red background and restore cycles and close passed |
| [move-event](examples/gui/move-event/README.md) | GTK 3 configure event geometry | Native release/DWARF Xvfb two moves, resize, exact titles and close passed |
| [eventssignals](examples/gui/eventssignals/README.md) | GTK 3 button activation and destroy signals | Native release/DWARF Xvfb mouse and Space output and close passed |
| [timer](examples/gui/timer/README.md) | GTK 3 repeating GLib timeout | Native release/DWARF Xvfb inactive silence, active ticks, restart and close passed |
| [simplemenu](examples/gui/simplemenu/README.md) | GTK 3 File menu | Native release/DWARF Xvfb menu Quit and WM close passed |
| [imagemenu](examples/gui/imagemenu/README.md) | GTK 3 stock menu and accelerators | Native release/DWARF Xvfb Alt+F menu Quit, Ctrl+Q and WM close passed |
| [toolbar](examples/gui/toolbar/README.md) | GTK 3 stock toolbar buttons | Native release/DWARF Xvfb keyboard navigation, tool Quit and WM close passed |
| [undoredo](examples/gui/undoredo/README.md) | GTK 3 toolbar sensitivity at counter limits | Native release/DWARF Xvfb both limits, reversal, tool Quit and WM close passed |
| [msgdialogs](examples/gui/msgdialogs/README.md) | GTK 3 four GTK message dialog types | Native release/DWARF Xvfb four titled dialogs, Escape and parent close passed |
| [colorselection](examples/gui/colorselection/README.md) | GTK 3 label foreground selection | Native release/DWARF Xvfb cancel, accept, color change and close passed |
| [fontselection](examples/gui/fontselection/README.md) | GTK 3 Pango font selection | Native release/DWARF Xvfb Cancel, Apply, OK and close passed |
| [dragndrop](examples/gui/dragndrop/README.md) | GTK 3 undecorated window drag | Native release/DWARF Xvfb ignored right drag, exact left drag and close passed |
| [aboutbox](examples/gui/aboutbox/README.md) | Reused archive dialog and fresh subtree dialogs | Xvfb release/DWARF PIE and archive non-PIE passed with review substitutes for missing archive PNGs |
| [windows](examples/gui/windows/README.md) | GTK 3 read-only text view and sidebar | Native release/DWARF Xvfb typing rejection, sidebar Close and WM close passed |
| [x11hello](examples/gui/x11hello/README.md) | Xlib square and greeting | Native release/DWARF Xvfb screens 0 and 1, exact redraw and key exit passed |
| [x11info](examples/gui/x11info/README.md) | Xlib display information | Native release/DWARF Xvfb two screens and depths, GDB depth 1 formatter and Callgrind passed |
| [getunicode, setunicode](lib/qchar/README.md) | AMD64 SysV RDI code unit pointer to RAX, constant G in AX. No dependencies | All 65536 units and partial register probe passed in release and debug |
| [sayhello](lib/sayhello/README.md) | AMD64 SysV no inputs, RAX borrowed UTF-16LE pointer. No dependencies | Release and debug payload checks passed. Qt widget untested, Qt Widgets missing |
| [square](examples/bindings/libpyfunctions/README.md) | AMD64 SysV RDI integer to RAX low square, flags clobbered. PIC with or without GOT setup | Both builds of each variant passed Python ctypes and demo tests |
| [static](lib/static/README.md) | writestring, AMD64 SysV no inputs, raw stdout write result in RAX, no dependencies | exact greeting, byte count and EBADF passed |
| [shared](lib/shared/README.md) | getversion, getversionstring1/2, printversionstring1/2, versionstring1. AMD64 SysV, GLib and libc, see API table | GLib version, both strings, mutable data, relocations and links passed |
| [libexample](examples/libraries/libexample/README.md) | Static archive and GLib shared object, AMD64 PIE | Default and symbolic release/debug passed exact redirected output and failure tests |
| [WriteString, Exit](examples/libraries/static-library/README.md) | Linux AMD64 static PIE, RSI bytes RDX count to RAX raw result, fixed zero exit | Release, debug, failed write and Callgrind passed |
| [GetString, SetString, GetStringPointer, SetStringPointer, WriteInternalString, WriteExternalString](examples/libraries/dynamic-library/README.md) | Linux AMD64 RSI/RDX byte span or slot addresses, exported hellostring data | Redirect and copy passed assembly probes, output, failure and Callgrind |
| [facrecursive and facrec](examples/math/facrecursive/README.md) | Recursive factorial 0..20, Linux AMD64 PIE | Native release/DWARF, GDB and Callgrind passed |
| [fibrecursive and fibrec](examples/math/fibrecursive/README.md) | Two recursive calls per step, AMD64 PIE | Native release/DWARF 0..30, GDB entry at 50 and Callgrind passed |
| [fibiterative and fibonacci](examples/math/fibiterative/README.md) | 128-bit exchange and add with carry, Linux AMD64 PIE | Native release/DWARF 187 terms, GDB and Callgrind passed |
| [minmax](examples/math/minmax/README.md) | Signed 16-bit list to AX and BX, Linux AMD64 PIE | Six GDB cases each in stripped release and DWARF passed |
| [quadraticequations](examples/math/quadraticequations/README.md) | Linux AMD64 CGI, binary GCD and fraction objects, PIE and static PIE | Release/DWARF exact fraction tests, GDB and Memcheck samples passed |
| [IP2Hex, htond, ntohd, ipv4_parse, ipv4_reverse](lib/networking/README.md) | Linux AMD64 PIC, dotted ASCII and byte order, register and SysV entries | Native 1024 octet positions per mode passed |
| [ip2hex](examples/networking/ip2hex/README.md) | Linux AMD64 PIE, two hexadecimal byte orders | Release/DWARF tests and Callgrind passed |
| [bits and BIT methods](examples/oop/bits/README.md) | AMD64 PIE, per-instance method slots, DL and carry, optional callbacks | Native release/DWARF and Memcheck passed |
| [databus](examples/oop/databus/README.md) | Linux AMD64 PIE, eight bit objects, null or bound callbacks | Release/DWARF 6 and 75 event traces and Memcheck passed |
| [xorshift](examples/random/xorshift/README.md) | Linux AMD64 PIE, per-sample RDTSC and 64-bit shifts | Native release/DWARF fixture, live counts and Callgrind passed |
| [congruentialrng](examples/random/congruentialrng/README.md) | Linux AMD64 PIE, one RDTSC seed and 64-bit recurrence | Native release/DWARF fixture, live counts and Callgrind passed |
| [mt19937-32](examples/random/mt19937-32/README.md) | Historical 31-bit results, string and manual decimal loops, AMD64 PIE | Eight million-value runs, archive layout and Callgrind passed |
| [mt19937-64](examples/random/mt19937-64/README.md) | Array, fallback and timed one-loop adaptation, Linux AMD64 PIE | All eight release/DWARF configurations passed |
| [liblcg](lib/random/liblcg/README.md) | Linux AMD64 PIC init_entropy and get_random_number, MUL and IMUL | Native archive ABI and four shared-library builds passed |
| [libchaos](lib/random/libchaos/README.md) | Linux AMD64 PIC init_entropy and get_random_number, constant provider | Native archive ABI and dword/quadword checks passed |
| [generator_template](lib/random/generator_template/README.md) | Linux AMD64 PIC, _do_math hook and four scalar getters, SSE2 | Native two constant-loading forms and replacement hook passed |
| [chaos_demo](examples/random/chaos_demo/README.md) | Linux AMD64 SSE4.1 PIE, archive and shared entry, libchaos or liblcg, two save policies | Native eight builds and conversion regression passed |
| [calculateparity and parity64](examples/ecc/calculateparity/README.md) | Linux AMD64 PIE, XOR fold over 64 bits | Both parities, four exhaustive word lanes and Callgrind passed |
| [checkparitybit and checkparity](examples/ecc/checkparitybit/README.md) | Linux AMD64 PIE, low-bit PF and high-bit LOOPNZ, even or odd | Six builds and both high-bit Callgrind runs passed |
| [hammingcode and hamming84](examples/ecc/hammingcode/README.md) | Linux AMD64 PIE, Hamming(7,4) and extended encoding | Native 256 inputs, 120 pairwise distances and Callgrind passed |
| [cgiroot](examples/cgi/cgiroot/README.md) | Linux AMD64 CGI, 16-byte brk increments and getcwd | Release/DWARF direct CGI, local staging and Callgrind passed |
| [cookies and setcookie](examples/cgi/cookies/README.md) | Linux AMD64 CGI, two fixed dummy responses | Direct release/DWARF tests, local staging and basics Callgrind passed |
| [downloaddata](examples/cgi/downloaddata/README.md) | Linux AMD64 CGI, own linked text as data.bin | Native release/DWARF exact bytes, local staging and Callgrind passed |
| [downloadfile](examples/cgi/downloadfile/README.md) | Linux AMD64 CGI, brk buffer, two PNG fixtures and two relative paths | Six native builds and local staging passed |
| [jsonobject](examples/cgi/jsonobject/README.md) | Linux AMD64 CGI, value and avalue response schemas | Four direct JSON tests, local staging and basics Callgrind passed |
| [parsejsonobject and cgi_read_post](examples/cgi/parsejsonobject/README.md) | Linux AMD64 CGI, form POST to JSON | Direct release/DWARF tests, POST Memcheck and Callgrind passed |
| [rawpostdata](examples/cgi/rawpostdata/README.md) | Linux AMD64 CGI, two POST byte views | Native release/DWARF boundary and POST Callgrind checks passed |
| [querystring and geturlparams](examples/cgi/querystring/README.md) | Linux AMD64 CGI, environment query to HTML table | Both names in release/DWARF and geturlparams Callgrind passed |
| [postrequest and getpostparams](examples/cgi/postrequest/README.md) | Linux AMD64 CGI, encoded POST and table views | Both names in release/DWARF and Callgrind passed |
| [webvars](examples/cgi/webvars/README.md) | Environment spans and XHTML table | Native release/DWARF synthetic envp and failed writes passed |
| [hexdump](examples/cgi/hexdump/README.md) | 32-column POST viewer with separate nibble conversion | Release/DWARF tests through 1 MiB passed |
| [easter](examples/math/easter/README.md) | Gregorian Easter 1583 through 3000 | Native release/DWARF 1418 Sundays and failed writes passed |
| [AddArrays](lib/math/addarrays/README.md) | Fixed eight-float AVX module and non-PIE C++ consumer | Release/DWARF guards, aliases and output passed |
| [addarrays-avx](examples/math/addarrays-avx/README.md) | Add eight unaligned binary32 values with YMM registers | Native release/DWARF output, flush failure and guarded aliases passed |
| [addarrays-avx2](examples/math/addarrays-avx2/README.md) | Add eight unaligned 32-bit integers modulo 2^32 | Native release/DWARF output, flush failure and guarded aliases passed |
| [addarrays-sse](examples/math/addarrays-sse/README.md) | Add four 16-byte-aligned binary32 elements with VEX XMM instructions | Native release/DWARF output, flush failure and guarded aliases passed |
| [addarrays-scalar](examples/math/addarrays-scalar/README.md) | Add binary32 elements one at a time with VADDSS | Native release/DWARF output, flush failure and guarded aliases passed |
| [addarrays-fpu](examples/math/addarrays-fpu/README.md) | Add binary32 elements using one free x87 stack slot | Native release/DWARF output, flush failure and guarded aliases passed |
| [addarrays-gpr](examples/math/addarrays-gpr/README.md) | 64-bit integer arrays | Native release/DWARF output, flush failure and guarded aliases passed |
| [AVX-512](examples/math/addarrays-avx512/README.md) | 16 binary32 sums with ZMM | Release and DWARF output, flush errors and guarded aliases passed under Intel SDE SKX |
| [addarrays-multithread](examples/math/addarrays-multithread/README.md) | Threaded AVX2 addition | Native release/DWARF 8 threads, million sums, 34 guarded tails and failed output passed |
| [forkdemo](examples/ipc/forkdemo/README.md) | Parent and two child binary counters | Native release/DWARF three PID sequences and failed writes passed |
| [forkprimer](examples/ipc/forkprimer/README.md) | Low-nibble conversion and child exit status | Native release/DWARF 13 PID and status cases plus output failure passed |
| [pipedemo1](examples/ipc/pipedemo1/README.md) | One-process pipe | Native release/DWARF three records, descriptor exhaustion and output failure passed |
| [pipedemo2](examples/ipc/pipedemo2/README.md) | Child sends three greetings | Native release/DWARF child messages, descriptor exhaustion and output failure passed |
| [pipedemo3](examples/ipc/pipedemo3/README.md) | Parent sends paragraph | Native release/DWARF both layouts, descriptor exhaustion and child output failure passed |
| [pipedemo4](examples/ipc/pipedemo4/README.md) | Seven iovecs or separate writes | Native release/DWARF single and multi-digit descriptors plus failures passed |
| [pipedemo5](examples/ipc/pipedemo5/README.md) | Transfer a sentence and wait | Native release/DWARF both dialogues, descriptor exhaustion and output failure passed |
| [pipedemo6](examples/ipc/pipedemo6/README.md) | Two-pipe acknowledgment or ls to wc | Native release/DWARF byte stream, acknowledgment, isolated ls and wc plus failures passed |
| [hello](examples/ipc/hello/README.md) | Greeting child for execve | Native release/DWARF greeting and failed output passed |
| [exeapp1](examples/ipc/exeapp1/README.md) | Empty or named execve argument vector | Native release/DWARF greeting and missing helper passed |
| [exeapp2](examples/ipc/exeapp2/README.md) | Pass two arguments to a child | Native release/DWARF argument counts, names, spacing and missing helper passed |
| [exeapp3](examples/ipc/exeapp3/README.md) | One-variable environment for Bash | Native release/DWARF explicit TESTVAR, direct script and missing helper passed |
| [exeapp4](examples/ipc/exeapp4/README.md) | Two historical command vectors via local probe | Native release/DWARF synthetic browser argv and envp only passed |
| [extxterm](examples/ipc/extxterm/README.md) | FIFO and stderr redirection, direct entry or main | Six private PTY builds passed. xterm absent |
| [sigfpe](examples/ipc/sigfpe/README.md) | Handle SIGFPE by exit or retry | Native release/DWARF integer fault, continuation and diagnostic failure passed |
| [sigint](examples/ipc/sigint/README.md) | Restart interrupted input | Native release/DWARF seven input boundaries and two SIGINT deliveries passed |
| [sigusr](examples/ipc/sigusr/README.md) | Signal-controlled one-second loop | Native release/DWARF PID, STOP/CONT, USR1 and failed writes passed |
| [threads](examples/ipc/threads/README.md) | Anonymous stacks and atomic decrement | Native release/DWARF three writers, 100000 complete lines and output failure passed |
| [lockdemo](examples/ipc/lockdemo/README.md) | Blocking advisory locks | Native release/DWARF two readers, two writers and unchanged fixtures passed |
| [notify](examples/ipc/notify/README.md) | Send a notification over private D-Bus | Native release/DWARF Notify payload, mapped GTK fixture, close and rejection passed |
| [speak and tick](examples/ipc/fifo/README.md) | Blocking FIFO peers | Release/DWARF both orders, 300-byte boundary, EOF and collision passed |
| [kirk and spock](examples/ipc/queues/README.md) | System V message queue | Release/DWARF collision, bounded messages and removal passed |
| [semdemo and semrm](examples/ipc/semaphores/README.md) | Blocking semaphore with guarded removal | Release/DWARF contention, SEM_UNDO, PTY restoration and removal passed |
| [sqlite-opendatabase](examples/database/sqlite-opendatabase/README.md) | Open and close SQLite | Native release/DWARF creation, populated fixture preservation, failed flush and error diagnostics passed |
| [mysqlclientinfo](examples/database/mysqlclientinfo/README.md) | MySQL client version with fixture | Native release/DWARF synthetic client version and failure checks passed |
| [mysqlversion](examples/database/mysqlversion/README.md) | MySQL main frontend with fixture | Native release/DWARF synthetic main return, version and failures passed |
| [mysqlserverinfo](examples/database/mysqlserverinfo/README.md) | Local MySQL server version | Native release/DWARF socket arguments, version, failure and teardown checks passed |
| [mysqldatabase](examples/database/mysqldatabase/README.md) | Stream database names | Native release/DWARF SQL, rows, NULL, partial fetch failure and cleanup passed |
| [mysqluuid](examples/database/mysqluuid/README.md) | MySQL UUID query | Native release/DWARF UUID SQL, read-only field, failure and cleanup tests passed |
| [unzip](examples/compression/unzip/README.md) | Extract example.zip | Native release/DWARF extraction, overwrite, argv, status and fork failure passed |
| [unzip_docx_hack](examples/compression/unzip_docx_hack/README.md) | Extract DOCX container | Native release/DWARF DOCX extraction, argv, status and fork failure passed |
| [zip](examples/compression/zip/README.md) | Recursive ZIP launcher | Native release/DWARF argv, fork and exec failure checks passed |
| [zip_docx_hack](examples/compression/zip_docx_hack/README.md) | ZIP launcher with short program name | Native release/DWARF argv, fork and exec failure checks passed |
| [libmodulo97](lib/modulo97/README.md) | Decimal parsing and raw modulo 97 | Native release/DWARF 40492 calls per mode including carry and boundary probes passed |
| [mod97template](examples/validation/mod97template/README.md) | Synthetic checksum template consumer | Native release/DWARF 511 checks per configuration passed |
| [bebankacc](examples/validation/bebankacc/README.md) | Belgian bank account number checksum | Native release/DWARF 519 checks per configuration passed |
| [beidcard](examples/validation/beidcard/README.md) | Belgian ID card checksum | Native release/DWARF 519 checks per configuration passed |
| [besiscard](examples/validation/besiscard/README.md) | Belgian SIS card number checksum | Native release/DWARF 517 checks per configuration passed |
| [structmsg](examples/validation/structmsg/README.md) | Structured message checksum | Native release/DWARF 519 checks per configuration passed |
| [bedrvrlic](examples/validation/bedrvrlic/README.md) | Belgian drivers license checksum | Native release/DWARF 517 checks per configuration passed |
| [bevatnr](examples/validation/bevatnr/README.md) | Belgian VAT number checksum | Native release/DWARF 517 checks per configuration passed |
| [berrn](examples/validation/berrn/README.md) | Belgian Rijksregister number checksum | Native release/DWARF 518 checks per configuration passed |
| [vatchecker](examples/validation/vatchecker/README.md) | Capture local HTTP reply through pipe and brk | Native release/DWARF exact GET, 1 MiB and failure tests passed |
| [vatchecker-cgi](examples/validation/vatchecker-cgi/README.md) | Synthetic VAT CGI exchange | Native release/DWARF form isolation, response lengths and failure tests passed |
| [viesvatchecker](examples/validation/viesvatchecker/README.md) | Stream local VIES response | Native release/DWARF form length, framing and binary boundaries passed |
| [httpclient](examples/networking/httpclient/README.md) | HTTP client with brk and receive timeout | Native release/DWARF GET bytes, one-second timeout, heap boundaries and refusal passed |
| [sockettest](examples/networking/sockettest/README.md) | 1000-byte streaming client | Native release/DWARF request bytes, 1000-byte boundaries and refusal passed |
| [httpsocket](examples/networking/httpsocket/README.md) | 10240-byte streaming client | Native release/DWARF request bytes, 10240-byte boundaries and refusal passed |
| [socket](examples/networking/socket/README.md) | 100-byte streaming client | Native release/DWARF request bytes, 100-byte boundaries and refusal passed |
| [httpserver](examples/networking/httpserver/README.md) | Forking local HTTP server | Native release/DWARF single and concurrent requests, reaping, version and busy port passed |
| [ftpsocket](examples/networking/ftpsocket/README.md) | Fixed local FTP dialogue | Native release/DWARF nine commands, split replies and bounds passed |
| [sslsocket](examples/networking/sslsocket/README.md) | Local TLS file capture | Native release/DWARF binary TLS reply, refusal of wrong name and untrusted peer, truncation and file checks passed |
| [gpm_mouse_client](examples/mouse/gpm_mouse_client/README.md) | GPM coordinate reader | Native release/DWARF registration, split reads, keyboard echo and signed coordinates passed |
| [gpm_mouse_modifiers](examples/mouse/gpm_mouse_modifiers/README.md) | GPM click modifiers | Native release/DWARF 128 combinations, press filtering and EOF tests passed |
| [gpm_ncurses_menu](examples/mouse/gpm_ncurses_menu/README.md) | Raw ANSI mouse menu | Native release/DWARF hover, boundaries, clicks and cursor restoration passed |
| [gpm_roi_windows](examples/mouse/gpm_roi_windows/README.md) | GPM region routing | Native release/DWARF full ANSI frames, quadrant transitions, buttons and Ctrl+D passed |
| [l2cap-client](examples/bluetooth/l2cap-client/README.md) | L2CAP greeting | Native release/DWARF packed PSM, invalid address and packet checks passed |
| [rfcomm_client](examples/bluetooth/rfcomm_client/README.md) | RFCOMM stream client | Native release/DWARF fixed synthetic endpoint and stream greeting checks passed |
| [rfcomm_server](examples/bluetooth/rfcomm_server/README.md) | RFCOMM receiver | Native release/DWARF occupied path, peer address, EOF and binary data passed |
| [set_flush_timeout](examples/bluetooth/set_flush_timeout/README.md) | Flush timeout packet model and controller build | Native release/DWARF six handle and completion tests passed, radio ELF checked only |
| [hci_inquiry_scan](examples/bluetooth/hci_inquiry_scan/README.md) | Offline inquiry record decoder | Historical fixture results only. OWNER_IMPLEMENTATION_PENDING, NOT_RUN / OWNER_TEST_PENDING |
| [elf64header](non-pie/elf64header/README.md) | Handmade ELF64 headers and syscall variants | 164 and 173 bytes, both modes passed header, disassembly, native greeting and failed output checks |
| [memcpy](non-pie/legacy/memcpy/README.md) | Agner Fog i386 memcpy | 99588 guarded cases per mode and ISA passed in qemu-i386 |
| [memmove](non-pie/legacy/memmove/README.md) | Agner Fog i386 memmove | 198404 guarded cases per mode and ISA passed in qemu-i386 |
| [memset](non-pie/legacy/memset/README.md) | Agner Fog i386 memset | 99588 guarded cases per mode and ISA passed in qemu-i386 |
| [smc_example1](examples/system/smc_example1/README.md) | Relocate a fixed greeting | Native release/DWARF two greetings, page permissions and denied mprotect passed |
| [smc_example4](examples/system/smc_example4/README.md) | Copy with register continuation | Native release/DWARF R15 continuation, output and denied mprotect passed |
| [smc_example1](non-pie/legacy/smc_example1/README.md) | Scheibler example 1 | both QEMU modes passed exact two-line greeting |
| [smc_example2](non-pie/legacy/smc_example2/README.md) | Scheibler example 2 | both QEMU modes passed 04h and single notice |
| [smc_example3](non-pie/legacy/smc_example3/README.md) | Scheibler example 3 | both QEMU modes passed 0Dh and 03h |
| [bootloader16](non-pie/bootloader16/README.md) | FAT12 loader and greeting | floppy and ISO layouts and ten libx86emu RAM boots passed, system QEMU unavailable |
| [bootloader64](non-pie/bootloader64/README.md) | Direct long mode | sector and ISO layouts, guest page tables and native text buffer passed, full boot needs system QEMU |
| [bootcd](non-pie/bootcd/README.md) | El Torito shell and PEM images | four layouts and seven BIOS simulations passed, system QEMU unavailable |
| [_start for main](lib/system/README.md) | Linux AMD64 initial stack to main(argc, argv, envp), exit via syscall | Native release and DWARF startup probe passed |
| [parse_bdaddr, format_bdaddr](lib/bluetooth/README.md) | Linux AMD64 PIC, see module contracts | 1536 guarded round trips and five malformed strings per mode passed |
| [parity64, parity, checkparitybit, checkparity, checkparity63, hamming84](lib/ecc/README.md) | Linux AMD64 PIC, see module contracts | all 256 bytes, eight byte positions and Hamming equations passed in both modes |
| [cgi_lookup, cgi_read_post](lib/cgi/README.md) | Linux AMD64 PIC, see module contracts | seven synthetic POST cases per mode passed |
| [BITGet, BITSet, BITReset, BITLoad, BITInvert](lib/oop/README.md) | Linux AMD64 PIC, see module contracts | five methods and callback ABI passed both modes after adding ELF loader for five relative relocations |
| [decimal_line, install_signal, wait_child, ipc_key](lib/ipc/README.md) | Linux AMD64 PIC, see module contracts | signal restoration, raw child status, decimal line and 255 keys passed per mode |
| [local_address, local_connect, send_request](lib/networking/README.md) | Linux AMD64 PIC, see module contracts | port boundaries, guard bytes, 2048 local bytes and EPIPE passed per mode |
| [solve_sudoku](lib/algorithms/README.md) | Linux AMD64 PIC, see module contracts | 324 guarded single-cell cases per mode passed |
| [read_exact](lib/io/README.md#exact-length-input) | Fill a span from a descriptor, returning the unfilled suffix | Both modes passed 257 sizes, guards, EOF and EBADF |
| [gpr, fpu, scalar, sse, avx, avx2, avx512 addition, avx2_addarrays_float and generate_data](lib/math/addarrays/README.md#other-addition-kernels) | Nine PIC array routines with separate count and alignment contracts | Eight native exports passed per build, AVX-512 tested via separate SDE driver |
| Historical qmake build variants | RETIRED as obsolete NASM-era generators | NOT_APPLICABLE. Assembly entry points retained under direct builds, including all nine functions.pro inputs in lib/system and lib/time |
