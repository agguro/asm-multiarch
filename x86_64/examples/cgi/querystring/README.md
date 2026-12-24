# CGI query string table

Run `make` and `env -i QUERY_STRING='a=1&b=2' build/release/querystring`.
This Linux AMD64 PIE displays the encoded fields as a two-column table.
The archive, GNU-as review, staging and both NASM subtree programs use
the same QUERY_STRING scan. The basics name is geturlparams.

[Environment lookup](../../../lib/cgi/environment.s) compares the key
including its equals sign. The LODSB loop counts bytes to the terminator.
An absent variable leaves only the page heading and footer. An empty
string gives the historical no-parameters message. The [renderer](../table.inc)
splits on ampersands and the first equals sign in each pair. It escapes
angle brackets and preserves repeated fields, plus signs and percent
escapes. Failed writes return 1.

GNU as and ld produce stripped and DWARF builds with listings.
`make variants` tests both names with synthetic environments, prefix
collisions and /dev/full. It stages each program and matching form under
its local site directory. To select the older name directly use
`make PROGRAM=geturlparams CONFIG=basics`. The forms preserve the
[archive controls](../../../../nasm-archive/examples/common-gateway-interface/html/querystring.html).
Use only synthetic entries. No server or browser is started.
`make callgrind` profiles, `make again` rebuilds and `make pristine` cleans.
