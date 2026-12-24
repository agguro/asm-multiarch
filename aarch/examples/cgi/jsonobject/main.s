// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Return the selected four-field JSON object as CGI text.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
    .type   response, %object
response:
    // Preserve the text/html response consumed as text by the original pages.
    .ascii  "Content-type: text/html\n\n"
    .ascii  "{ \"name\": \"demo\", \"website\": \"https://example.invalid\", "
    .ifdef  BASICS
    .ascii  "\"email\": \"emailaddress\", \"avalue\": 7 }"
    .else
    .ascii  "\"email\": \"demo@example.invalid\", \"value\": 7 }"
    .endif

    .include "../fixed.inc"
