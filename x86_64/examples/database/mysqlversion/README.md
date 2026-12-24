# Returning main and a MySQL library call

The archive example and review define main. The entry adapter
calls it on a SysV stack and exits with its return value. The shared
[reporter](../version.inc) flushes printf output before returning.
Run `make` and `build/release/runtime/mysqlversion` for the staging
PIE and runtime lookup. The archive's -no-pie selection is retained
for both direct links. It is an optional historical build choice.

`make variants` tests both entry and link configurations in release
and DWARF builds with a synthetic client.
For a real direct build, use `make CONFIG=system CLIENT_SONAME=libmysqlclient.so.21 check`
with the installed SONAME. The MySQL library is not
installed here. No server or credentials are required.
