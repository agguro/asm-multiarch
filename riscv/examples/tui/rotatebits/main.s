# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Compare significant-word rotation with signed field rotation.
# Reference:    Hacker's Delight (leading zeros in the archive algorithm).
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .bss
bits:
    .skip   65

    .if     ARCHIVE
    .equ    VALUE, 10856
    .else
    .equ    VALUE, 0xff64
    .equ    WIDTH, 6
    .section .rodata
original:
    .asciz  "Original:       "
left:
    .asciz  "\nRotate 3 Left:  "
right:
    .asciz  "\nRotate 2 Right: "
newline:
    .asciz  "\n"

    .macro  label_text address
    lla     a1, \address
    li      a0, STDOUT
    call    print_stringz
    bltz    a0, .Lerror
    .endm
    .endif

    .section .text
    .p2align 2
# Print a0 as 64 bits and LF (archive) or six low bits (subtree).
# Return count or negative errno. Clobbers volatile state and bits.
    .type   show_bits, @function
show_bits:
    lla     a1, bits
    .if     ARCHIVE
    li      a2, 0
    li      a3, '0'
.Ldigit:
    srli    a4, a0, 63              # Save the outgoing bit before shifting
    slli    a0, a0, 1
    add     a4, a4, a3
    add     t0, a1, a2
    sb      a4, 0(t0)
    addi    a2, a2, 1
    li      t6, 64
    bltu    a2, t6, .Ldigit
    li      a4, 10
    sb      a4, 64(a1)
    li      a2, 65
    li      a0, STDOUT
    tail    write_span
    .else
    addi    sp, sp, -16
    sd      ra, 8(sp)
    li      a2, WIDTH
    call    u64tobin
    mv      a1, a0
    ld      ra, 8(sp)
    addi    sp, sp, 16
    li      a0, STDOUT
    tail    print_stringz
    .endif
    .size   show_bits, .-show_bits

# Linux entry, fixed sample values. Exit 1 on output error.
    .global _start
    .type   _start, @function
_start:
    .if     !ARCHIVE
    label_text original
    .endif
    li      a0, VALUE
    call    show_bits
    bltz    a0, .Lerror
    .if     ARCHIVE
    li      a0, VALUE
    call    rotateLeft
    .else
    label_text left
    li      a0, VALUE
    li      a1, WIDTH
    li      a2, 3
    call    srol
    call    show_bits
    bltz    a0, .Lerror
    label_text right
    li      a0, VALUE               # Restart both directions at the original
    li      a1, WIDTH
    li      a2, 2
    call    sror
    .endif
    call    show_bits
    bltz    a0, .Lerror
    .if     !ARCHIVE
    label_text newline
    .endif
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
