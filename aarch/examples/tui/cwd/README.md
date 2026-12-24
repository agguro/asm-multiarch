# Physical working directory

The [NASM archive](../../../../nasm-archive/examples/basics/cwd.asm) and
review copy grow a private buffer by 16 bytes and print the final NUL
before the newline. The [subtree version](../../../../x86_64/tui/basics/cwd/cwd.s)
grows by 64 and calls [strlen](../../../lib/strings/README.md) to exclude
the terminator. Both use [write_span](../../../lib/io/README.md).
The [shared macros](../../../include/linux/cwd.inc) retry only ERANGE
and restore the original break. Use only in a standalone process with
exclusive ownership of brk. Errors exit with status 1.

With [the Armv8-A tools](../../../README.md), run from this directory.

```sh
make
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/subtree/cwd
make VARIANT=archive
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/cwd
make check variants
make clean
```

Both modes and variants passed five QEMU user cases each including long
paths, spaces, embedded newline and failed stdout. The final switch back
to the subtree build also passed.
