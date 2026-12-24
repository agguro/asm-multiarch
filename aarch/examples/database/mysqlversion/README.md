# Returning main for MySQL client version

The [original assembly](../../../../nasm-archive/support/Examples/Builds/qmake/mysqlversion/mysqlversion.asm)
exports main. The obsolete qmake generator remains retired. The Linux
[entry adapter](../../../lib/system/README.md) calls main and exits with
its returned status. The direct links retain the historical fixed layout.
Runtime lookup uses PIE.
The [maintained port](../../../../x86_64/examples/database/mysqlversion/README.md)
shares a reporter that calls mysql_get_client_info and flushes printf.
No database connection or credentials are needed.

With [the Armv8-A tools](../../../README.md), use `make` for runtime
lookup and `make variants` to test both modes with a synthetic library.
The [loader](../mysql.inc) tries libmysqlclient.so, .so.24, .so.21 and
libmariadb.so.3. To run the fixture after tests, use

```sh
qemu-aarch64 -L /usr/aarch64-linux-gnu -E LD_LIBRARY_PATH="$PWD/build/release/runtime/fixture" build/release/runtime/mysqlversion
```

All four QEMU builds printed `MySQL client Version: fixture-8.5`
and detected failed writes. Runtime tests also rejected a missing symbol.
`make CONFIG=system CLIENT_SONAME=libmysqlclient.so.21 check` failed
because target -lmysqlclient was absent. Supply the actual target SONAME
for an installed development library. Use `make clean` for local products.
