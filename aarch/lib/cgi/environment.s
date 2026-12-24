// =============================================================================
// Project:      asm-linux-maintenance
// File:         environment.s
// Description:  Find the first matching CGI key without modifying envp.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// cgi_lookup takes a null-terminated pointer vector in x0, a key including
// '=' in x1, and its nonzero byte count in x2. Return a borrowed value
// pointer in x0 or null if absent. Clobbers x0, x3-x7 and NZCV.
    .global cgi_lookup
    .type   cgi_lookup, %function
cgi_lookup:
    mov     x3, x0
.Lnext:
    ldr     x0, [x3], #8
    cbz     x0, .Ldone
    mov     x4, x1
    mov     x5, x2
.Lcompare:
    ldrb    w6, [x0], #1
    cbz     w6, .Lnext              // Short environment string
    ldrb    w7, [x4], #1
    cmp     w6, w7
    b.ne    .Lnext
    subs    x5, x5, #1
    b.ne    .Lcompare
.Ldone:
    ret
    .size   cgi_lookup, .-cgi_lookup

    .section .note.GNU-stack,"",%progbits
