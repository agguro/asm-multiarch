# Raw POST viewer

Run `make`, then pipe a synthetic body directly into the Linux AMD64 CGI.

```sh
printf abc | env -i REQUEST_METHOD=POST CONTENT_LENGTH=3 build/release/rawpostdata
```

The two passes from view-raw-POSTed-data and its GNU-as staging copy
display the whole POST body, including any multipart framing. The first
turns bytes outside printable ASCII into dots and uses terminated HTML
numeric references. The second keeps the raw bytes in hexadecimal. AX
holds the two separated nibbles. Adding seven after ASCII 9 produces
A through F. Each full row contains 16 bytes.

The [reader](../../../lib/cgi/post.s) accepts at most 5120 bytes here.
A larger declared length selects the historical size message. Empty
bodies give empty columns. Other methods exit silently. Bad lengths,
short reads and failed writes return 1. No input is stored on disk.

Use `make test-all` to check release and DWARF ELF metadata and compare
both columns for synthetic binary and boundary cases. `make install`
stages a local multipart form and executable. No server is launched.
`make again` rebuilds and `make pristine` removes local build files.
