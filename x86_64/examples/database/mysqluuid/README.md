# Print a server-generated UUID

The archive, MySQLUUID subtree, review and staging programs use
`select uuid()` with mysql_use_result and mysql_fetch_row. The first
field of each row is printed as a line. The original overwrote the
terminator in client storage. Here strlen and write_span leave it intact.
A null row means either exhaustion or failure, distinguished by mysql_errno.
An SQL NULL field prints NULL. The client diagnostic is read before freeing
the result, closing the connection and ending the library.

`make variants` checks both the staging runtime lookup and historical direct
link in release and DWARF modes. The private fixture checks exact SQL,
a synthetic read-only UUID, empty results, query and fetch errors, output failure and
cleanup order. No live server was tested. Follow the
[local session instructions](../mysqlserverinfo/README.md) for the system
link and sandbox. Create an empty asm_fixture schema in that disposable
instance before running `build/release/runtime/mysqluuid --local`.
