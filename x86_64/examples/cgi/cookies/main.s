# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Four historical dummy cookie fields followed by an HTML body.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
response:
    .ascii  "Set-Cookie:UserID=XYZ\n"
    .ascii  "Set-Cookie:Password=******\n"
    # Domain and Path are separate cookie names in this demonstration.
    .ifdef  basics
    .ascii  "Set-Cookie:Domain=www.agguro.be\n"
    .else
    .ascii  "Set-Cookie:Domain=www.agguro.org\n"
    .endif
    .ascii  "Set-Cookie:Path=/\n"
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<pre>Check your browser"
    .ifdef  basics
    .ascii  "'s"
    .endif
    .ascii  " cookies for UserID, Password, Domain and Path cookie</pre>"

    .include "../fixed.inc"
