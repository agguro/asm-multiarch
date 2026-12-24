# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Reply to a CGI request with one of two fixed JSON schemas.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
response:
    # Preserve the text/html response consumed as text by the original pages.
    .ascii  "Content-type: text/html\n\n"
    .ascii  "{ \"name\": \"demo\", \"website\": \"https://example.invalid\", "
    .ifdef  basics
    .ascii  "\"email\": \"emailaddress\", \"avalue\": 7 }"
    .else
    .ascii  "\"email\": \"demo@example.invalid\", \"value\": 7 }"
    .endif

    .include "../fixed.inc"
