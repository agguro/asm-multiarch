# Open or create a SQLite database

Use `make test-all` for isolated release and DWARF tests. A direct run
of build/release/sqlite-opendatabase opens or creates test.sqlite in its
working directory. Use a disposable directory. This example creates no
tables. It retains the subtree and staging links to SQLite's open and
close documentation in its output.

The program links libsqlite3.so.0 and libc directly with ld. It checks
the 32-bit return code, keeps the extended error number across calls,
and prints the handle-owned error string before closing. A failed open
can still need cleanup. If there is no handle, sqlite3_errstr describes
the original code. Status 1 reports a database or output failure.

`make MODE=debug memcheck` and `make MODE=debug callgrind` exercise
creation, a populated synthetic file checked for byte equality and a
directory in place of the database. The harness also checks failed
stdout directly against /dev/full. The historical test.sqlite is untouched.
