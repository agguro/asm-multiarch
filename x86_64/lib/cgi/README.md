# CGI environment and request body

`make test-all` builds cgi.a and cgi.so in both modes. The assembly
probe links the archive without a runtime allocator and checks seven
synthetic environments and pipe bodies.

[**cgi_lookup**](environment.s) takes envp in RDI, a key including the
equals sign in RSI and its nonzero byte length in RDX. RAX points to
the first matching value or is zero. The caller retains the environment.

[**cgi_read_post**](post.s) requires exclusive process break ownership.
Avoid mixing this routine with libc allocation. Supply envp in RDI,
the unsigned size limit in ESI and a POST requirement in EDX (0 or 1).
EAX returns 1 for wrong method, 2 for too large or 3 for other errors.
On success EAX is zero, RSI is the previous break and start of the body,
RDX is the size and R8 points to the length text. Four zero bytes follow
the data. Restore the original break with sys_brk after use. Both functions
use volatile registers and flags as specified in their headers.
