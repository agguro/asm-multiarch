# Inspect the initial argument vector

Use `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/subtree/arguments one two`.
This Armv8-A Linux PIE reads argc and argv directly at entry. Its cursor
keeps the initial stack aligned for AAPCS64 calls. Use only synthetic inputs,
as the program prints every argument verbatim. Returned write errors exit 1.

* The default [subtree version](../../../../x86_64/examples/tui/arguments/README.md)
  counts the program name, uses [reciprocal multiplication](../../../lib/conversion/README.md)
  and measured writes, then prints a space after each user argument.
* `make CONFIG=archive` follows nasm-archive/examples/basics/arguments.asm.
  It excludes the program name, uses division and one-byte writes, and
  separates user arguments without a trailing space. The 20 decimal
  positions have a separate NUL byte.

Run `make variants` to check release and debug with cross binutils and QEMU.
Each passed seven cases covering empty and binary strings, whitespace,
multiple count digits and failed output. Use `make clean` for local cleanup.
