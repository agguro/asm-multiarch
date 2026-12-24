# Link the greeting from a static archive

The linker extracts the needed object from libhello.a. The executable
contains the code for both procedures and runs without an interpreter
or runtime libraries. These Linux AMD64 routines use the original
case-sensitive symbol names and syscall argument registers.

| Symbol | Input | Result | Clobbers |
| --- | --- | --- | --- |
| WriteString | RSI bytes, RDX length | RAX raw stdout write result | RAX, RDI, RCX, R11, flags |
| Exit | None | Fixed zero thread exit status | No return |

WriteString performs one write. The client handles a short or failed
write with a separate status-one exit. For the distinct fixed-message
function see [writestring](../../../lib/static/README.md).

GNU make and binutils build a static PIE. `make` builds stripped release
using libhello.a. `make debug` builds DWARF using libhello-dev.a. Both
generate listings. The original STABS build is represented by DWARF.
`make -j4 test-all` and `make callgrind` passed. The [Python test](../../../tests/libraries/hello.py)
verifies the exact greeting, successful exit, failure on /dev/full and
optional instruction and jump collection in a temporary directory.

The original makefile, libhello.def and NASM sources are in
`x86_64/examples/tui/basics/static-library`. The maintained client
retains the RIP-relative addressing of the GNU-as staging version
in `x86_64_consolidated/libraries/static-library`.
