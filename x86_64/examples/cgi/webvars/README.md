# CGI environment

Use **only synthetic environments**. This program prints every entry, including
any secrets a server or shell passes to it. Never deploy it on a live server.

Run `make variants` for release and DWARF tests plus local staging of the
binary, license and GET form under each build's site directory. No browser
or server is required. Try `env -i DEMO='a=b' build/release/archive/webvars`.
Select `CONFIG=basics` for the XHTML table. Other targets include `again`,
`debug`, `callgrind` (empty environment), `install` and `pristine`.

G. Adam Stanislav's 2000 example and Agguro's 64-bit update use the initial
Linux stack to locate envp. The archive, review, staging and tui/cgi versions
show each entry in a span with a trailing break. The tui/basics variant
searches again for the first equals sign and marks empty values undefined.
Both now skip the actual argument count, bound the delimiter search by the
NUL scan, escape HTML text and check writes. The table retains its optional
stylesheet link. The local form replaces the historical jQuery request.
See LICENSE for redistribution conditions.
