# AArch64 shared function for Python

Agguro's [NASM example](../../../../x86_64/examples/tui/python_module/)
uses a saved register for the GOT. The [maintained wrapper](../../../../x86_64/examples/bindings/libpyfunctions/)
declares both widths explicitly to prevent C int truncation. This port
keeps its source-relative lookup and versioned links.

[square](libpyfunctions.s) takes an unsigned 64-bit x0 and returns the
product modulo 2⁶⁴ in x0. The Armv8-A AAPCS64 function preserves NZCV
and other registers and has no library dependencies. VARIANT=got forms
the GOT base in saved x19 using ADRP and ADD. VARIANT=staging retains
the saved frame but omits that calculation.

With the [cross tools](../../../README.md), use `make`, `make debug`,
`make VARIANT=staging check`, `make -j4 test-all` or `make clean`.
The shared object libpyfunctions.so.1.0.0 has SONAME libpyfunctions.so
under build/MODE/VARIANT. The QEMU caller uses the target loader with
a process-local search path. All four mode and variant pairs passed
version checks and 4,116 dynamic calls each.

With AArch64 Python 3 and ctypes, run `make demo` or
`make MODE=debug VARIANT=staging demo`. Expect squares of 1 through 10
in four-column fields. After a default build, `functions.square(65536)`
returns 4294967296. Target Python was missing here, so the ctypes demo
has no runtime result. The host Python test drives the assembly caller.
