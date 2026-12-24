# Download the text section

This Linux AMD64 CGI writes the data.bin attachment headers followed
by its own linked machine instructions. The archive, review, staging
and both subtree examples locate the bytes at the entry point. The
basics label data also starts at that address. The maintained PIE
links main.o first and uses GNU ld's _etext to include write_span.
The body omits ELF headers and data sections. Treat it as binary data.

Build with `make`. Use `build/release/downloaddata >build/release/response`
to capture the full response including headers. The program itself
creates no file. Failed output returns 1. `make test-all` checks style,
ELF and exact GET and POST response bytes using GNU objcopy to extract
.text from each stripped and DWARF build. Python also checks /dev/full.

`make install` stages a local client with both historical request methods
and the executable under build/release/site. The original [archive page](../../../../nasm-archive/examples/common-gateway-interface/html/downloaddata.html)
remains available. No server or browser is started. `make callgrind`
profiles with stdout discarded. `make again` rebuilds and `make pristine`
cleans the build directory.
