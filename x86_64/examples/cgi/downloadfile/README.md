# Download a fixed PNG

This Linux AMD64 CGI opens a fixed relative path under a trusted
working directory. It takes no client-supplied filename. `make install`
stages a POST client and a local executable with its PNG under
build/release/CONFIG/site. Run from that site's bin directory, for
example `cd build/release/archive/site/bin && ./downloadfile >response`
after staging. No browser or server is configured.

| CONFIG | Path relative to working directory | Fixture |
| --- | --- | --- |
| archive (default) | logo.png | Original 381×137 archive PNG |
| review | logo.png | 40×39 staging PNG, identical to the [review logo](../../gui/gtk3/resources/pictures/logo.png) |
| subtree | downloads/logo.png | Original 381×137 PNG shared with the basics copy |

The two subtree versions agree on the downloads directory. The archive
and GNU-as ports use the current directory. Each opens read-only, sizes
with fstat and grows the break for a single buffer. The program checks
for a regular file, refuses final symlinks, retries interrupted reads
and sends the attachment only after reading every declared byte.
It restores the break and closes the descriptor. Diagnostics go to
stderr to avoid mixing them into the CGI body. Failure returns 1.

GNU as and ld build a CRT-free PIE. `make variants` checks all three
layouts in release and DWARF and stages each locally. Python uses
temporary directories for exact PNG and synthetic byte comparisons,
empty and missing files, directories, symlinks, FIFOs, constrained heap
and /dev/full. `make callgrind` profiles the default layout.
`make again` rebuilds and `make pristine` removes local build files.
