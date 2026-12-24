# =============================================================================
# Project:      asm-linux-maintenance
# File:         post.s
# Description:  Read exactly CONTENT_LENGTH bytes into private break storage.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .section .rodata
method_key:
    .ascii  "REQUEST_METHOD="
method_key_end:
length_key:
    .ascii  "CONTENT_LENGTH="
length_key_end:
post:
    .asciz  "POST"

    .section .text
    .p2align 2

# cgi_read_post takes envp in a0, unsigned 32-bit limit a1 and a nonzero
# a2 to require POST. Return a0=1 for wrong method, 2 above limit, 3 on
# other errors. On success a0=0, a1=body, a2=size, a3=borrowed length text.
# Four writable zero bytes follow the body. The caller must exclusively
# own brk and restore it to a1. Clobbers volatile registers.
    .global cgi_read_post
    .type   cgi_read_post, @function
cgi_read_post:
    .cfi_startproc
    addi    sp, sp, -32
    .cfi_def_cfa_offset 32
    sd      ra, 8(sp)
    .cfi_offset ra, -24
    sd      a0, 16(sp)
    sw      a1, 24(sp)
    beqz    a2, .Lsize
    lla     a1, method_key
    lla     a2, method_key_end
    sub     a2, a2, a1
    call    cgi_lookup
    beqz    a0, .Lskip
    lla     a1, post
.Lmethod:
    lbu     a2, 0(a0)
    addi    a0, a0, 1
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    bne     a2, a3, .Lskip
    bnez    a2, .Lmethod            # Match the terminator as well
.Lsize:
    ld      a0, 16(sp)
    lla     a1, length_key
    lla     a2, length_key_end
    sub     a2, a2, a1
    call    cgi_lookup
    beqz    a0, .Lbad
    mv      a3, a0
    lwu     a4, 24(sp)
    mv      a5, zero
    li      a6, 10
.Ldigit:
    lbu     a7, 0(a0)
    addi    a0, a0, 1
    addi    a7, a7, -'0'
    li      t6, 9
    bgtu    a7, t6, .Lbad           # Includes empty text
    mul     a5, a5, a6
    add     a5, a5, a7          # Previous value bounded by UINT32_MAX
    bgtu    a5, a4, .Llarge
    lbu     a7, 0(a0)
    bnez    a7, .Ldigit

    mv      a0, zero
    li      a7, SYS_BRK
    ecall
    mv      a4, a0
    addi    a6, a5, 4
    add     a6, a4, a6
    bltu    a6, a4, .Lbad
    mv      a0, a6
    li      a7, SYS_BRK
    ecall
    bne     a0, a6, .Lbad
    mv      a1, a4
    mv      a2, a5
.Lread:
    beqz    a2, .Lready
    li      a0, STDIN
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    ble     a0, zero, .Lshort
    add     a1, a1, a0
    sub     a2, a2, a0
    j       .Lread
.Lready:
    # Body length may leave the cursor unaligned.
    .irp    i, 0, 1, 2, 3
    sb      zero, \i(a1)
    .endr
    mv      a1, a4
    mv      a2, a5
    mv      a0, zero
    j       .Ldone
.Lshort:
    mv      a0, a4
    li      a7, SYS_BRK
    ecall
.Lbad:
    li      a0, 3
    j       .Ldone
.Lskip:
    li      a0, 1
    j       .Ldone
.Llarge:
    li      a0, 2
.Ldone:
    ld      ra, 8(sp)
    addi    sp, sp, 32
    .cfi_restore ra
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   cgi_read_post, .-cgi_read_post

    .section .note.GNU-stack,"",@progbits
