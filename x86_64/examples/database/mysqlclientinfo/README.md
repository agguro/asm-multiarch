# MySQL client version

`make` builds the staging-style runtime loader. Run
`build/release/runtime/mysqlclientinfo` to report the version without
making a database connection. The [loader](../mysql.inc) tries
libmysqlclient.so, .so.24, .so.21 and libmariadb.so.3 in that order.
A missing library or symbol gives status 1.

The archive, review and subtree link directly. On a host with the
development library run `make CONFIG=system CLIENT_SONAME=libmysqlclient.so.21 check`
with the installed SONAME. This host lacks -lmysqlclient.

`make variants` tests both runtime lookup and direct linking against a
local assembly fixture in release and DWARF builds. The synthetic version
is deliberately labeled fixture-8.5. Tests cover failed output and
a missing function in the runtime path. The direct fixture binary needs
the harness's private library path. No real client version was verified.
