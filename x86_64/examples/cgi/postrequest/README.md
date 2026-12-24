# Display POST fields

Run `make`, then use a synthetic form directly on stdin.

```sh
printf 'a=10&b=20&c=30' | env -i CONTENT_LENGTH=14 build/release/postrequest
```

The archive, GNU-as review, staging and both NASM subtree versions use
CONTENT_LENGTH alone. The shared [POST reader](../../../lib/cgi/post.s)
checks decimal digits and reads exactly that many bytes into brk storage.
The displayed count retains leading zeros. Missing or malformed length,
more than 1 MiB, premature EOF or output failure returns 1.

The first view displays the encoded body with HTML metacharacters
escaped. The second uses the same [table renderer](../table.inc) as
querystring. Repeated fields stay in order. Plus signs and percent
escapes stay literal. The maintained version closes the span after
the raw data and stops at the declared length.

Linux AMD64 PIE with GNU binutils and no CRT. `make variants` checks
both postrequest and the basics name getpostparams in release and DWARF,
then stages matching copies of the [archive form](../../../../nasm-archive/examples/common-gateway-interface/html/postrequest.html)
locally. Test with synthetic entries only. No browser or server is launched.
Use `make PROGRAM=getpostparams CONFIG=basics` for the older name.
`make callgrind` profiles an empty POST, `make again` rebuilds and
`make pristine` cleans.
