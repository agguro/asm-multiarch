// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Stream guarded Sudoku boards from a regular test input file.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    INPUT, 83*4             // Two canaries around 81 cells
    .equ    OUTPUT, INPUT+4         // Prepend the status word
    .section .bss
    .balign 4
record:
    .skip   OUTPUT

    .section .text
    .p2align 2

// Process entry. Exit 0 at EOF or 1 for a partial record or output failure.
// Keep the address in x19 across both library calls.
    .global _start
    .type   _start, %function
_start:
    adr     x19, record
.Lread:
    mov     x0, #STDIN
    add     x1, x19, #4
    mov     x2, #INPUT
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #INPUT
    b.ne    .Lerror
    add     x0, x19, #8
    bl      solve_sudoku
    str     w0, [x19]
    mov     x0, #STDOUT
    mov     x1, x19
    mov     x2, #OUTPUT
    bl      write_span
    cmp     x0, #OUTPUT
    b.eq    .Lread
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
