# CGI working directory

Run `make` and `build/release/cgiroot` in a synthetic directory.
This Linux AMD64 CGI reports the process working directory, which
depends on how the server launches it. The program does not look up a
server setting. The text/html header, blank line and raw getcwd byte
count including the trailing NUL match the original wire format.
Use only for local demonstrations with trusted directory names.

The archive, review, staging and both subtree copies grow the break
16 bytes at a time. [Shared cwd macros](../../../include/linux/cwd.inc)
retain that step size and retry only ERANGE. A removed directory cannot
be repaired by growing the buffer. Diagnostics go to stderr and the
historical error body to stdout. Failures return 1.

GNU as and ld build a CRT-free PIE. `make test-all` checks isolated
temporary paths, removal, /dev/full, ELF metadata and style for release
and DWARF. `make again` rebuilds, `make callgrind` profiles and
`make pristine` cleans. The [archive client](../../../../nasm-archive/examples/common-gateway-interface/html/cgiroot.html)
and both subtree clients used jQuery from different locations.
`make install` stages the executable and a dependency-free HTML client
under build/release/site/{bin,html}. The button requests /bin/cgiroot.
No web server or browser is started or configured.
