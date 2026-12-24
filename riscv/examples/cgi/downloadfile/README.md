# Download a fixed PNG

The [NASM archive](../../../../nasm-archive/examples/common-gateway-interface/downloadfile.asm)
uses logo.png in the working directory. The review and staging copies
use a smaller asset. The subtree uses downloads/logo.png. This port
keeps the [maintained checks](../../../../x86_64/examples/cgi/downloadfile/README.md)
and [write_span](../../../lib/io/README.md). Linux RISC-V 64 openat uses
the native O_NOFOLLOW value and fstat uses the LP64 layout. Only regular
files are accepted. The program owns brk and reads the entire file before
sending the attachment. Diagnostics go to stderr. Errors exit 1.

With [the cross tools](../../../README.md), use `make variants` to test and
stage all selections or `make CONFIG=archive install` for one. Substitute
review or subtree to select another layout. Run only from a trusted site
directory. The example accepts no user filename.

```sh
cd build/release/archive/site/bin
qemu-riscv64 -L /usr/riscv64-linux-gnu ./downloadfile >response
```

All six release and debug QEMU builds passed exact PNG, empty and
synthetic binary comparisons, missing file, directory, FIFO, final
symlink and failed write checks. A 128 MiB sparse file exceeded a
64 MiB QEMU guest address space and exercised allocation failure.
The POST client and assets stay in local build directories. No browser,
server or native Callgrind session ran. Use `make pristine` to clean.
