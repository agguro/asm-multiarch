# Open or create test.sqlite

Port of [the x86_64 example](../../../../x86_64/examples/database/sqlite-opendatabase/README.md)
and its original subtree source at
`x86_64/examples/tui/basics/database/sqlite/sqlite-open-a-database/sqlite-opendatabase.asm`.
See the database group in the source map for staging provenance.

The Armv8-A AAPCS64 PIE calls sqlite3_open and sqlite3_close. A failed
open may still supply a handle. Print the extended code and message
before releasing it with sqlite3_close_v2. Without a handle use the
original code and sqlite3_errstr. Expect an open status and documentation
links, plus a diagnostic on database failure. Database and output errors
exit 1.

Run `make test-all` with cross binutils, target glibc and qemu-aarch64
for release and DWARF tests. The default assembly double has a separate
SONAME and never accesses files. It checks success, allocation failure,
extended errors and busy close. The harness also redirects to /dev/full.

With target libsqlite3.so.0, use `make CONFIG=system test-all` for
temporary file creation, populated file preservation and a directory
blocking creation. The target library was missing, so these checks remain
unrun. Only from a disposable directory, invoke the absolute path to
`build/release/system/sqlite-opendatabase` under
`qemu-aarch64 -L /usr/aarch64-linux-gnu`. It opens or creates test.sqlite
in the current directory and creates no tables.
