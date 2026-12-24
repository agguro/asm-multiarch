// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Verify modulo97 result, carry and stack with both spellings.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   48                      // Method, value, 32 bytes including NUL

    .section .text
    .p2align 2
// Read complete records from a regular file. Reject bad selectors,
// short records, inconsistent status or failed output with exit 1.
    .global _start
    .type   _start, %function
_start:
    adr     x19, record
    mov     x20, sp
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #48
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #48
    b.ne    .Lbad
    ldp     x9, x0, [x19]
    strb    wzr, [x19, #47]
    add     x1, x19, #16
    tbz     x9, #8, .Ldispatch
    mov     x1, #0                  // Invalid count must avoid a null read
    sub     x9, x9, #256
    cmp     x9, #1
    b.eq    .Ldispatch
    cmp     x9, #5
    b.ne    .Lbad
    sub     x10, x0, #1
    cmp     x10, #18
    b.ls    .Lbad
.Ldispatch:
    .set    index, 0
    .irp    fn, modulo97.checkLength, modulo97.parseNumber, modulo97.calculate, modulo97.check
    cmp     x9, #index
    b.ne    1f
    bl      \fn
    b       .Lstatus
1:
    .set    index, index+1
    .endr
    .irp    fn, Modulo97.CheckLength, Modulo97.ParseNumber, Modulo97.Calculate, Modulo97.Check
    cmp     x9, #index
    b.ne    1f
    bl      \fn
    b       .Lstatus
1:
    .set    index, index+1
    .endr
    b       .Lbad
.Lstatus:
    cset    x2, cs
    cmp     x1, x2
    b.ne    .Lbad
    cmp     sp, x20
    b.ne    .Lbad
    stp     x0, x1, [x19]
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #16
    bl      write_span
    cmp     x0, #16
    b.eq    .Lread
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
