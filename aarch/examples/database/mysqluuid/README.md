# mysqluuid on AArch64

Stream SELECT UUID() with mysql_use_result and write_span. Expect one server-generated UUID followed by a newline. The fixture supplies a fixed UUID.

Based on `nasm-archive/examples/database/mysqluuid.asm` and
[the maintained session example](../../../../x86_64/examples/database/mysqluuid/README.md).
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
`build/release/runtime/mysqluuid --local`. Query examples also require an
asm_fixture schema.
