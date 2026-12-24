# String values and addresses in a shared library

The client prints eight lines while changing how it accesses a string.
First it passes its own bytes. It then reads the exported library bytes,
uses GetString with a direct syscall and calls WriteInternalString.
It changes the exported slots directly, calls SetString, dereferences
GetStringPointer and finally supplies new slots via SetStringPointer.

## Assembly interface

These Linux AMD64 routines use RSI and RDX as a pair, including for
returns. C callers need an adapter. No external runtime library is
required by libhello.so. The exported objects are hellostring (bytes),
hellostring.pointer and hellostring.length (eight-byte slots).

| Symbol | Input | Result | Clobbers |
| --- | --- | --- | --- |
| GetStringPointer | None | RSI and RDX point to pointer and length slots | RSI, RDX |
| GetString | None | RSI bytes, RDX length | RSI, RDX, flags |
| SetString | RSI bytes, RDX length | Update current slots | RAX, RCX, RSI, RDX, flags |
| SetStringPointer | RSI and RDX point to slots | Redirect or copy as selected below | RAX, RCX, RSI, RDX, flags |
| WriteExternalString | RSI bytes, RDX length | RAX raw stdout write result | RAX, RDI, RCX, R11, flags |
| WriteInternalString | None | RAX raw stdout write result | Same plus RSI, RDX |

The caller owns the bytes and must keep them readable while selected.
This example has one process-wide pair of slots and assumes serialized
access.

- `VARIANT=redirect` retains caller slot addresses. Keep both slots alive
  and writable. Later SetString calls write through them. This preserves
  the NASM indirection using private writable data in place of rewriting
  the loader's global offset table.
- `VARIANT=copy` reads both supplied values once into the library slots,
  following staging. Later edits to the supplied slots have no effect.

## Build and verification

GNU make and binutils build a PIE with an executable-relative loader
path and libhello.so.1.0 with the libhello.so link. Use `make` for
redirect release, `make debug VARIANT=copy` for copy with DWARF,
or `make again` to rebuild. Both modes generate listings.

`make -j4 variants` passed both modes of both variants. The
[assembly probe](../../../tests/libraries/pointer_probe.s) verifies
address identity, subsequent slot changes and setter write-through.
The [Python test](../../../tests/libraries/dynamic.py) checks all nine
exports, exact output and /dev/full. Both `make callgrind` and
`make VARIANT=copy callgrind` passed.

Original makefile, libhello.def and NASM sources are in
`x86_64/examples/tui/basics/dynamic-library`. The maintained builds
retain symbolic binding from `x86_64_consolidated/libraries/dynamic-library`.
