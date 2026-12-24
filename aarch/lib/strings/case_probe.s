// =============================================================================
// Project:      asm-linux-maintenance
// File:         case_probe.s
// Description:  Invoke one case routine on guarded records before a protected page.
// Memory Layout:
//   Each 16-byte header contains offset and span size. Payloads begin with
//   64 guard bytes, followed by a terminated string and optional tail guards.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    AT_HWCAP, 16

    .section .bss
    .balign REGION
buffer:
    .skip   REGION
guard:
    .skip   REGION

    .section .rodata
    .balign 4
methods:
    .word   toupper - methods
    .word   toupper_gpr - methods
    .word   toupper_xmm - methods
    .word   toupper_ymm - methods
    .word   toupper_zmm - methods
    .word   tolower - methods
    .word   tolower_gpr - methods
    .word   tolower_xmm - methods
    .word   tolower_ymm - methods
    .word   tolower_zmm - methods
    .word   switchcase - methods
    .word   switchcase_gpr - methods
    .word   switchcase_xmm - methods
    .word   switchcase_ymm - methods
    .word   switchcase_zmm - methods
    .word   switchcase_branch - methods
    .equ    METHOD_COUNT, (. - methods) / 4

    .section .text
    .p2align 2
// Read a method index and record count. Return all transformed spans.
// Exit 77 if a vector routine lacks ASIMD, 1 on invalid input, I/O,
// failed protection or an unexpected return pointer or register change.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    add     x10, sp, #16
    add     x10, x10, x9, lsl #3
.Lenv:
    ldr     x9, [x10], #8
    cbnz    x9, .Lenv
.Laux:
    ldp     x9, x27, [x10], #16
    cbz     x9, .Lbad
    cmp     x9, #AT_HWCAP
    b.ne    .Laux
    adr     x0, guard
    mov     x1, #REGION
    mov     x2, #0
    mov     x8, #SYS_MPROTECT
    svc     #0
    cbnz    x0, .Lbad

    sub     sp, sp, #128
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #16
    bl      read_exact
    cbnz    x0, .Lbad
    ldp     x19, x20, [sp]
    cmp     x19, #METHOD_COUNT
    b.hs    .Lbad
    cbz     x20, .Lbad
    adr     x21, methods
    ldrsw   x9, [x21, x19, lsl #2]
    add     x21, x21, x9
    mov     x9, #5
    udiv    x10, x19, x9
    msub    x22, x10, x9, x19       // Legacy indices 0, 5, 10. Branch is 15.
    cmp     x22, #2
    b.lo    .Lrecord
    tbz     x27, #1, .Lunsupported
.Lrecord:
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #16
    bl      read_exact
    cbnz    x0, .Lbad
    ldp     x23, x24, [sp]
    cmp     x24, #65
    b.lo    .Lbad
    adds    x9, x23, x24
    b.cs    .Lbad
    cmp     x9, #REGION
    b.hi    .Lbad
    adr     x9, buffer
    add     x23, x9, x23
    mov     w0, #STDIN
    mov     x1, x23
    mov     x2, x24
    bl      read_exact
    cbnz    x0, .Lbad
    add     x25, x23, #64
    mov     x26, sp
    mov     x28, #28
    mov     x29, #29
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]
    str     x29, [sp, #96]
    mov     x0, x25
    mov     x1, #1
    mov     x2, #2
    mov     x3, #3
    blr     x21
    cmp     sp, x26
    b.ne    .Lbad
    cmp     x0, x25
    b.ne    .Lbad
    add     x9, sp, #16
    .irp    reg, x19, x20, x21, x22, x23, x24, x25, x26, x27, x28, x29
    ldr     x10, [x9], #8
    cmp     \reg, x10
    b.ne    .Lbad
    .endr
    cbnz    x22, .Loutput
    cmp     x19, #15
    b.eq    .Loutput
    cmp     x1, #1
    b.ne    .Lbad
    cmp     x2, #2
    b.ne    .Lbad
    cmp     x3, #3
    b.ne    .Lbad
.Loutput:
    mov     w0, #STDOUT
    mov     x1, x23
    mov     x2, x24
    bl      write_span
    cmp     x0, x24
    b.ne    .Lbad
    subs    x20, x20, #1
    b.ne    .Lrecord
    mov     w0, #0
    b       .Lexit
.Lunsupported:
    mov     w0, #77
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
