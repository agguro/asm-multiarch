# Call a 64-bit assembly function from Python

Run `make demo` to print the squares of 1 through 10 in four-character
fields. After `make`, Python callers in this directory can import
`functions` and call `functions.square(65536)` to get 4294967296.

The Linux AMD64 SysV function `square` takes the integer in RDI and
returns its square modulo 2⁶⁴ in RAX. It clobbers RAX and arithmetic
flags. The low half of the IMUL product is the same for signed and
unsigned inputs. The wrapper explicitly selects unsigned 64-bit ctypes
arguments and results to prevent default C int truncation.

## Build and verification

GNU make and binutils build libpyfunctions.so.1.0.0 with the original
SONAME libpyfunctions.so and relative links for .so, .so.1 and .so.1.0.
The object has no external dependencies. The wrapper resolves it relative
to its source, so no current-directory loader search path is needed.

- `make VARIANT=got` loads the global offset table base into saved RBX
  with RIP-relative LEA. This preserves the purpose of the NASM call/pop
  prologue without a synthetic return address.
- `make VARIANT=staging` retains the saved frame without the unused GOT
  calculation, following the staging port.
- `make debug` builds with DWARF. Outputs are isolated by mode and variant.

`make -j4 test-all` passed both modes of both variants. The
[Python test](../../../tests/bindings/square.py) checks version links,
ten boundary cases, 4096 deterministic inputs and the exact printed
demonstration from another working directory.

The original source, Makefile and Python files by agguro are in
`x86_64/examples/tui/python_module`. The staging reference is
`x86_64_consolidated/bindings/libpyfunctions/libpyfunctions.s`.
