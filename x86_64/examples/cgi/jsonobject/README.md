# A fixed JSON response

Build with `make` and run `build/release/archive/jsonobject` to see the
CGI headers and JSON text. The archive, GNU-as review and staging
and tui/cgi page use the numeric key value. `make CONFIG=basics`
selects avalue and the placeholder emailaddress used in get-JSON-object.
Both return the number 7. The maintained fixtures substitute synthetic
identity and contact strings for historical details.

The [archive page](../../../../nasm-archive/examples/common-gateway-interface/html/jsonobject.html)
parses the response as text. The program retains its text/html header,
spacing and absence of a terminal newline. The local client posts to
/bin/jsonobject and displays the raw text and fields from either schema.
The backend ignores the request body and exits 1 on write failure.

GNU as and ld produce a Linux AMD64 PIE with listings and no CRT.
`make variants` checks both builds in release and DWARF with exact
byte and Python JSON checks, then stages each client and program in
its local site directory. No browser or server is launched. Use
`make CONFIG=basics callgrind` to profile, `make again` to rebuild
and `make pristine` to remove local builds.
