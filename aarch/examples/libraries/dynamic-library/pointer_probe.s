// =============================================================================
// Project:      asm-linux-maintenance
// File:         pointer_probe.s
// Description:  Distinguish borrowed mutable slots from a value snapshot.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .data
    .balign 8
pointer:
    .quad   bytes
length:
    .quad   2
bytes:
    .ascii  "ab"

    .section .text
    .p2align 2
// Linux entry. Require slot identity, subsequent value semantics and
// setter write-through. Return 1 on any discrepancy.
    .global _start
    .type   _start, %function
_start:
    adr     x19, pointer
    adr     x20, length
    adr     x21, bytes
    mov     x0, x19
    mov     x1, x20
    bl      SetStringPointer
    bl      GetStringPointer
    .if REDIRECT
    cmp     x0, x19
    b.ne    .Lfail
    cmp     x1, x20
    .else
    adrp    x2, :got:hellostring.pointer
    ldr     x2, [x2, :got_lo12:hellostring.pointer]
    cmp     x0, x2
    b.ne    .Lfail
    adrp    x2, :got:hellostring.length
    ldr     x2, [x2, :got_lo12:hellostring.length]
    cmp     x1, x2
    .endif
    b.ne    .Lfail
    add     x2, x21, #1
    str     x2, [x19]
    mov     x2, #1
    str     x2, [x20]
    bl      GetString
    add     x2, x21, #REDIRECT
    cmp     x0, x2
    b.ne    .Lfail
    cmp     x1, #2-REDIRECT
    b.ne    .Lfail
    mov     x0, x21
    mov     x1, xzr
    bl      SetString
    bl      GetString
    cmp     x0, x21
    b.ne    .Lfail
    cbnz    x1, .Lfail
    ldr     x2, [x20]
    cmp     x2, #1-REDIRECT
    b.ne    .Lfail
    ldr     x2, [x19]
    add     x3, x21, #1-REDIRECT
    cmp     x2, x3
    b.ne    .Lfail
    mov     w0, wzr
    b       .Lexit
.Lfail:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
