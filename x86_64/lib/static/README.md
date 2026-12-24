# The static library greeting

`writestring` has no arguments. It sends a fixed newline-terminated
greeting to stdout in one Linux write syscall. RAX returns the raw
byte count or negative errno. A short write is visible to the caller.
It clobbers RAX, RDI, RSI, RDX, RCX, R11 and flags. No runtime library
or optional CPU extension is required.

GNU make and binutils produce libstatic.a (an alias for static.a) and
the staging static.so from the same PIC object. Use `make` for release
or `make debug` for DWARF. `make -j4 test-all` passed both modes. The
[Python test](../../tests/libraries/static.py) checks the archive alias
and loads the shared object in children to check the exact output,
byte count and raw -EBADF result with stdout closed.

The NASM sources in `nasm-archive/examples/libraries/static` and
`x86_64/examples/tui/libraries/static` match byte for byte. Their
Makefiles build the archive with ar rcs. The GNU-as references are
`nasm-review/examples/libraries/static/static.s` and
`x86_64_consolidated/libraries/static/static.s`. RIP-relative message
addressing keeps the staging improvement.
