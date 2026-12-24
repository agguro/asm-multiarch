# CGI cookie headers

This historical teaching response contains four fixed dummy cookies.
Domain and Path are cookie names here. The Password field is a synthetic
literal. Never put real credentials into this demonstration. Running the
assembly program directly prints bytes without changing a browser.

* `make` builds `build/release/archive/cookies` from the archive, GNU-as
  review, staging and tui/cgi version. Its Domain value ends in .org.
  The GET client now requests /bin/cookies to match the executable.
* `make CONFIG=basics` builds `build/release/basics/setcookie` with
  the .be value, possessive wording and POST form from set-cookies.

Both Linux AMD64 PIEs use write_span and exit 1 if stdout fails.
GNU as and ld need no CRT. `make variants` checks GET and POST response
bytes, client paths and /dev/full in release and DWARF. It stages both
clients and executables under their local build directories via
`make install`. No browser or server is launched. The original
[archive client](../../../../nasm-archive/examples/common-gateway-interface/html/cookies.html)
remains available. `make CONFIG=basics callgrind` profiles setcookie,
`make again` rebuilds and `make pristine` removes local builds.
