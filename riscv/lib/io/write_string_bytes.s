# =============================================================================
# Project:      asm-linux-maintenance
# File:         write_string_bytes.s
# Description:  Traverse a NUL-terminated string using one-byte writes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Descriptor a0, terminated bytes a1. Return zero or negative errno
# after a possible prefix. Clobbers LP64D volatile state.
    .global write_string_bytes
    .type   write_string_bytes, @function
write_string_bytes:
    .cfi_startproc
    addi    sp, sp, -32
    sd      ra, 8(sp)
    .cfi_adjust_cfa_offset 32
    .cfi_offset ra, -24
    sw      a0, 16(sp)
.Lbyte:
    lbu     a0, 0(a1)
    beqz    a0, .Ldone
    sd      a1, 24(sp)
    lw      a0, 16(sp)
    li      a2, 1
    call    write_span
    ld      a1, 24(sp)
    addi    a1, a1, 1
    bgez    a0, .Lbyte
.Ldone:
    ld      ra, 8(sp)
    addi    sp, sp, 32
    .cfi_restore ra
    .cfi_adjust_cfa_offset -32
    ret
    .cfi_endproc
    .size   write_string_bytes, .-write_string_bytes

    .section .note.GNU-stack,"",@progbits
