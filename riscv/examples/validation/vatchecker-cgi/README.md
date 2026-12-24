# CGI to loopback GET

Run `make test-all` for direct release and DWARF tests under QEMU.

The CGI process requires a single argument with the disposable loopback
listener port, REQUEST_METHOD=POST and decimal CONTENT_LENGTH. Feed
`countrycode=XX&number=0000000001` on stdin without a trailing newline.
Only XX with ten synthetic digits is supported. Never enter real data.

The archive HTML posted countrycode and number. Its assembly, the review
and staging versions leave the form read unfinished and use a fixed
183-byte response offset. This version checks the complete body before
connecting, inserts the digits into the first GET path field and shares
the [pipe and brk receiver](../vatchecker/README.md). It strips the
first CRLF header block and labels the body as JSON. The local fixture
must send plain close-delimited data. There is no chunk or JSON decoder.
Malformed forms and missing response separators exit 1.

The [form](vatchecker.html) preserves the field names and JSON view with
text-only rendering. It needs a disposable loopback-only web server
mapping /bin/vatchecker to a wrapper supplying the fixture port. Tests
invoke the CGI directly. No server installation or browser was tested.
Both builds passed the [x86 fixtures](../../../../x86_64/examples/validation/vatchecker-cgi/README.md) including seven malformed inputs with no connection.
