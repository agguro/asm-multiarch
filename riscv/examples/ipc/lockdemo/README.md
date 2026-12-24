# lockdemo on RISC-V 64

Coordinate readers and writers with advisory file locks.

The original [Beej exercise](http://beej.us/guide/bgipc/output/html/multipage/flocking.html)
uses a blocking F_SETLKW on the entire file and F_SETLK to unlock.
The LP64 flock record aligns both offsets at eight bytes. A zero length
covers future growth. The RISC-V 64 O_NOFOLLOW flag is 0x20000.

Use only a private directory with an existing disposable lockdemo.lock
for CONFIG=staging or lockdemo.c for CONFIG=subtree. The program opens
it read/write without creation or truncation. No argument selects a writer.
Any argument selects a reader. Press Return to acquire and again to release.
Tests and the optional native Callgrind target use temporary fixtures.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/lockdemo/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
