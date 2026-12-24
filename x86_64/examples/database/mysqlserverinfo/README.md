# MySQL server information

The archive, review and MySQLServerInfo subtree example initialize the
library, allocate a connection, call mysql_real_connect and print
mysql_get_server_info. The seventh and eighth arguments are on the stack.
The maintained version checks each acquisition and closes in reverse order.

Run `make variants` to check release and DWARF builds with both direct and
runtime binding. A private assembly fixture checks socket arguments and
reports cleanup calls on stderr. It simulates initialization, connection,
version and output errors. No server or network is involved.

`make` builds the runtime loader. For the historical system link use
`make CONFIG=system CLIENT_SONAME=libmysqlclient.so.21 check` with the
installed SONAME. This host lacks the development library.
Only in a disposable local sandbox with a synthetic asm_fixture account,
empty password and its own ./mysql.sock, run
`build/release/runtime/mysqlserverinfo --local`. Without that option the
program exits 2 before loading the client at runtime. Historical login
settings are intentionally omitted. A live session remains untested.
