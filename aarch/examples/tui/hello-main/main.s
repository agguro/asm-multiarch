// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Return from assembly main.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world from main\n"
    .equ    LENGTH, .-message

    .section .text
    .p2align 2
// Ignore argc, argv and envp. Return
// status 0 on complete output or 1 on error. Clobbers volatile registers.
    .global main
    .type   main, %function
main:
    .cfi_startproc
    stp     x29, x30, [sp, #-16]!
    .cfi_adjust_cfa_offset 16
    .cfi_offset 29, -16
    .cfi_offset 30, -8
    mov     x29, sp
    adr     x0, message
    mov     x1, #LENGTH
    bl      print
    cmp     x0, #LENGTH
    cset    w0, ne
    ldp     x29, x30, [sp], #16
    .cfi_restore 29
    .cfi_restore 30
    .cfi_adjust_cfa_offset -16
    ret
    .cfi_endproc
    .size   main, .-main

    .section .note.GNU-stack,"",%progbits
