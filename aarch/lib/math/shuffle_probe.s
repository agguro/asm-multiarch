// =============================================================================
// Project:      asm-linux-maintenance
// File:         shuffle_probe.s
// Description:  Return guarded byte permutations for three shuffle algorithms.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    LIMIT, 4096
    .equ    GUARDS, 10

    .section .bss
    .balign 8
header:
    .skip   16
storage:
    .skip   LIMIT + GUARDS

    .section .text
    .p2align 2
// Read selector, length and guarded bytes from a regular file. Exit 1
// on truncation or invalid fields. Exercise null zero-length calls first.
    .global _start
    .type   _start, %function
_start:
    .irp    name, fisher_yates_shuffle, sattolo_shuffle, merge_shuffle
    mov     x0, #0
    mov     x1, #0
    bl      \name
    .endr
    adr     x19, storage
.Lheader:
    mov     w0, #STDIN
    adr     x1, header
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lbad
    ldp     x20, x21, [x1]
    cmp     x20, #2
    b.hi    .Lbad
    cmp     x21, #LIMIT
    b.hi    .Lbad
    mov     w0, #STDIN
    mov     x1, x19
    add     x2, x21, #GUARDS
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, x2
    b.ne    .Lbad
    add     x0, x19, #5
    mov     x1, x21
    cbz     x20, .Lfisher
    cmp     x20, #1
    b.eq    .Lsattolo
    bl      merge_shuffle
    b       .Loutput
.Lfisher:
    bl      fisher_yates_shuffle
    b       .Loutput
.Lsattolo:
    bl      sattolo_shuffle
.Loutput:
    mov     w0, #STDOUT
    mov     x1, x19
    add     x2, x21, #GUARDS
    bl      write_span
    tbz     x0, #63, .Lheader
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
