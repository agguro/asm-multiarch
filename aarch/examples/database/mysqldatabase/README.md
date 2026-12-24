# mysqldatabase on AArch64

Stream SHOW DATABASES through mysql_use_result and write_span, one name per line. The fixture returns alpha and test%db and can inject SQL NULL or a fetch failure.

Based on `nasm-archive/examples/database/mysqldatabase.asm` and
[the maintained session example](../../../../x86_64/examples/database/mysqldatabase/README.md).
The Armv8-A Linux PIE passes all eight mysql_real_connect arguments in
x0 through x7 under AAPCS64. A failed operation exits 1 after releasing
acquired resources. The runtime loader rejects missing or extra arguments
with status 2 before opening the client.

Use `make` for runtime binding to a target client via glibc. Run
`make test-all` with cross binutils, target glibc and qemu-aarch64 for
release and DWARF tests using a private synthetic client. Both runtime
and direct fixture builds check output, failures and cleanup order in
a temporary directory. No database or network is needed.

For a system link only, adjust the installed SONAME in
`make CONFIG=system CLIENT_SONAME=libmysqlclient.so.21 check`.
The development library was unavailable here. No live session was tested.
Only inside a disposable isolated fixture with its own ./mysql.sock
and synthetic asm_fixture account with empty password, the invocation is
`build/release/runtime/mysqldatabase --local`. Query examples also require an
asm_fixture schema.
