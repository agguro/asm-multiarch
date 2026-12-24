# Advisory file locks

`make variants` exercises the subtree and staging filename choices in
release and DWARF builds. Each test uses a disposable file. Two readers
hold shared locks concurrently. A writer must wait for both readers,
then a second writer must wait for the first. The test checks the file
contents and missing-file error. `make MODE=debug callgrind` profiles
one uncontended writer in a temporary directory.

For manual use, build with `make` and create an empty lockdemo.lock in
a private test directory. Launch the absolute path to build/release/staging/lockdemo
from that directory in two terminals. No argument selects a write lock.
Any argument requests a read lock. Press Return to acquire and again
to release. With `CONFIG=subtree` use the name lockdemo.c instead.
The program never creates or truncates the file.

The [original exercise](http://beej.us/guide/bgipc/output/html/multipage/flocking.html)
uses a blocking F_SETLKW on the entire file, then F_SETLK to unlock.
A zero length also covers future growth. The Linux AMD64 flock structure
has four bytes of padding before the 64-bit offset. Error paths test RAX
explicitly after each syscall.
