# =============================================================================
# Project:      asm-linux-maintenance
# File:         array.inc
# Description:  Array initialization and 1000 outputs in five-column rows.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       Takuji Nishimura and Makoto Matsumoto, C version 2004/9/29.
# =============================================================================

    .include "linux.inc"

    .section .bss
    .balign 8
state:
    .skip   8*state_size
output:
    .skip   106*200+1

    .section .data
    .balign 8
index:
    .quad   state_size+1

    .section .rodata
    .balign 8
keys:
    .quad   0x12345, 0x23456, 0x34567, 0x45678
title:
    .ascii  "1000 outputs of genrand64_int64()\n"
title_end:

    .section .text
    .p2align 2
# Print 200 five-field rows and a final blank line. The fallback
# variant leaves the index sentinel intact for the first extraction.
    .global _start
    .type   _start, @function
_start:
    .ifndef fallback
    lla     a0, keys
    li      a1, 4
    call    init_by_array64
    .endif
    li      a0, STDOUT
    lla     a1, title
    lla     a2, title_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    lla     s1, output
    li      s2, 200
.Lrow:
    li      s3, 5
.Lfield:
    call    genrand64_int64
    mv      a1, s1
    call    print_uint64
    li      a0, 32
    sb      a0, 20(s1)
    addi    s1, s1, 21
    addi    s3, s3, -1
    bne     s3, zero, .Lfield
    li      a0, 10
    sb      a0, 0(s1)
    addi    s1, s1, 1
    addi    s2, s2, -1
    bne     s2, zero, .Lrow
    sb      a0, 0(s1)
    li      a0, STDOUT
    lla     a1, output
    li      a2, (106*200+1)
    call    write_span
    bltz    a0, .Lerror
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Input a0 key array and a1 positive quadword count. The first
# pass adds key and key index. The second subtracts the state index.
# Slot zero mirrors the last word when traversal returns to slot one.
    .macro  pass factor, keyed
    li      t3, \factor
1:
    addi    a7, a2, -1
    slli    t2, a7, 3
    add     t2, t2, a1
    ld      a0, 0(t2)
    srli    t0, a0, 62
    xor     a0, a0, t0
    mul     a0, a0, t3
    slli    t2, a2, 3
    add     t2, t2, a1
    ld      a7, 0(t2)
    xor     a0, a0, a7
    .if     \keyed
    slli    t2, a6, 3
    add     t2, t2, a4
    ld      a7, 0(t2)
    add     a0, a0, a7
    add     a0, a0, a6
    addi    a6, a6, 1
    remu    a6, a6, a5
    .else
    sub     a0, a0, a2
    .endif
    slli    t2, a2, 3
    add     t2, t2, a1
    sd      a0, 0(t2)
    addi    a2, a2, 1
    li      t6, state_size
    bltu    a2, t6, 2f
    sd      a0, 0(a1)
    li      a2, 1
2:
    addi    a3, a3, -1
    bne     a3, zero, 1b
    .endm
    .type   init_by_array64, @function
init_by_array64:
    addi    sp, sp, -32
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    sd      ra, 16(sp)
    li      a0, 19650218
    call    init_genrand64
    ld      ra, 16(sp)
    ld      a4, 0(sp)
    ld      a5, 8(sp)
    addi    sp, sp, 32
    lla     a1, state
    li      a2, 1
    li      a3, state_size
    bgeu    a3, a5, .Lkeyed
    mv      a3, a5
.Lkeyed:
    li      a6, 0
    pass    3935559000370003845, 1
    li      a3, (state_size-1)
    pass    2862933555777941757, 0
    li      a0, 0x8000000000000000
    sd      a0, 0(a1)
    ret
    .size   init_by_array64, .-init_by_array64

# Right-align a0 in twenty bytes at a1. Clobbers a0–a5 and t0.
    .type   print_uint64, @function
print_uint64:
    li      a2, 20
    li      a3, 10
.Ldigit:
    divu    a4, a0, a3
    remu    a5, a0, a3
    addi    a5, a5, '0'
    addi    a2, a2, -1
    add     t0, a1, a2
    sb      a5, 0(t0)
    mv      a0, a4
    bnez    a0, .Ldigit
    beqz    a2, .Ldone
    li      a5, 32
.Lpad:
    addi    a2, a2, -1
    add     t0, a1, a2
    sb      a5, 0(t0)
    bne     a2, zero, .Lpad
.Ldone:
    ret
    .size   print_uint64, .-print_uint64

    .section .note.GNU-stack,"",@progbits
