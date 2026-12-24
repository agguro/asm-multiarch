# Form fields to JSON

Build with `make`. This example accepts URL-style POST fields on stdin.
For example, run the following local command.

```sh
printf 'name=a&age=1' | env -i REQUEST_METHOD=POST CONTENT_LENGTH=12 build/release/parsejsonobject
```

The HTTP-style text/html header and blank line precede
`{"name":"a","age":"1"}`. The archive, review, staging and both NASM
subtree copies convert the separators as they scan. The maintained loop
retains plus-to-space conversion and leaves percent escapes literal.
Only the first equals sign splits each field. Repeated keys retain
their order. The empty body returns {}. Quotes, backslashes, angle
brackets, control bytes and non-ASCII bytes are escaped. Raw high bytes
map individually to U+0080 through U+00FF. Use ASCII form encoding.

The shared [environment lookup](../../../lib/cgi/environment.s) compares
complete keys. [cgi_read_post](../../../lib/cgi/post.s) requires sole
ownership of brk. It receives envp in RDI, limit in ESI and a method
check flag in EDX. Success returns EAX=0, RSI pointing at the previous
break, RDX length and R8 pointing to the length text. Restore the break
after use. The reader retries EINTR and refuses short input. The output
buffer allows six bytes per input byte up to a 1 MiB request.
Other methods exit silently. Bad lengths, malformed pairs, excess input
length or failed writes return 1.

GNU as and ld build Linux AMD64 PIEs. `make test-all` checks style, ELF,
release and DWARF responses including maximum expansion and /dev/full.
`make install` stages the program and a local POST client. It launches
no server or browser. `make again` rebuilds and `make pristine` cleans.
The original [archive client](../../../../nasm-archive/examples/common-gateway-interface/html/parsejsonobject.html)
remains available.
