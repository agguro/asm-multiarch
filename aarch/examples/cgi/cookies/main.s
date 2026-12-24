// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Preserve the two fixed responses with four dummy cookies.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
    .type   response, %object
response:
    .ascii  "Set-Cookie:UserID=XYZ\n"
    .ascii  "Set-Cookie:Password=******\n"
    // Domain and Path are separate cookie names in this demonstration.
    .ifdef  BASICS
    .ascii  "Set-Cookie:Domain=www.agguro.be\n"
    .else
    .ascii  "Set-Cookie:Domain=www.agguro.org\n"
    .endif
    .ascii  "Set-Cookie:Path=/\n"
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<pre>Check your browser"
    .ifdef  BASICS
    .ascii  "'s"
    .endif
    .ascii  " cookies for UserID, Password, Domain and Path cookie</pre>"

    .include "../fixed.inc"
