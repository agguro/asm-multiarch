# MySQL client version from process entry

The [NASM archive](../../../../nasm-archive/examples/database/mysqlclientinfo.asm),
review and subtree use direct calls. The staging conversion loads the
client at runtime. Both variants enter through _start and use libc exit.
The [maintained port](../../../../x86_64/examples/database/mysqlclientinfo/README.md)
shares a reporter that calls mysql_get_client_info and flushes printf.
No database connection or credentials are needed.

With [the Armv8-A tools](../../../README.md), use `make` for runtime
lookup and `make variants` to test both modes with a synthetic library.
The [loader](../mysql.inc) tries libmysqlclient.so, .so.24, .so.21 and
libmariadb.so.3. To run the fixture after tests, use

```sh
qemu-aarch64 -L /usr/aarch64-linux-gnu -E LD_LIBRARY_PATH="$PWD/build/release/runtime/fixture" build/release/runtime/mysqlclientinfo
```

All four QEMU builds printed `MySQL client Version: fixture-8.5`
and detected failed writes. Runtime tests also rejected a missing symbol.
`make CONFIG=system CLIENT_SONAME=libmysqlclient.so.21 check` failed
because target -lmysqlclient was absent. Supply the actual target SONAME
for an installed development library. Use `make clean` for local products.
