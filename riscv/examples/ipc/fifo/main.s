# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate blocking FIFO peers and decimal byte counts.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/fifos.html

    .include "linux.inc"
    .equ    SYS_MKNODAT, 33
    .equ    SYS_UNLINKAT, 35
    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_FSTATAT, 79
    .equ    AT_FDCWD, -100
    .equ    AT_SYMLINK_NOFOLLOW, 256
    .equ    EEXIST, 17
    .equ    fifo_mode, 010600
    .equ    nofollow, 0x20000
    .equ    capacity, 300

    .section .rodata
filename:
    .asciz  "fifo-buffer"
waiting:
    .ifdef  speaker
    .ascii  "waiting for readers...\n"
    .else
    .ascii  "waiting for writers...\n"
    .endif
waiting_end:
connected:
    .ifdef  speaker
    .ascii  "got a reader--type some stuff\n"
    .else
    .ascii  "got a writer\n"
    .endif
connected_end:
prefix:
    .ifdef  speaker
    .ascii  "speak: wrote "
    .else
    .ascii  "tick: read "
    .endif
prefix_end:
suffix:
    .ifdef  speaker
    .ascii  " bytes\n"
    .else
    .ascii  " bytes: \""
    .endif
suffix_end:
ending:
    .ascii  "\"\n"
ending_end:

    .section .bss
    .balign 8
metadata:
    .skip   128
buffer:
    .skip   capacity
digits:
    .skip   3

    .macro  output label, length
    lla     a1, \label
    .ifb    \length
    lla     a2, \label\()_end
    sub     a2, a2, a1
    .else
    mv      a2, \length
    .endif
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    .endm

    .section .text
    .p2align 2
# Linux entry. Use only a trusted private directory. Keep creator flag
# in s1, descriptor in s2, byte count in s3 and full-chunk flag in s4.
    .global _start
    .type   _start, @function
_start:
    mv      s1, zero
    li      a0, AT_FDCWD
    lla     a1, filename
    li      a2, fifo_mode
    mv      a3, zero
    li      a7, SYS_MKNODAT
    ecall
    beqz    a0, .Lcreated
    li      t6, -EEXIST
    bne     a0, t6, .Lbad
    li      a0, AT_FDCWD
    lla     a1, filename
    lla     a2, metadata
    li      a3, AT_SYMLINK_NOFOLLOW
    li      a7, SYS_FSTATAT
    ecall
    bnez    a0, .Lbad
    lw      a0, metadata+16         # RISC-V 64 Linux stat.st_mode
    li      t0, 0170000
    and     a0, a0, t0
    li      t6, 010000
    bne     a0, t6, .Lbad
    j       .Lopen
.Lcreated:
    li      s1, 1
.Lopen:
    output  waiting
    li      a0, AT_FDCWD
    lla     a1, filename
    .ifdef  speaker
    li      a2, nofollow+1
    .else
    li      a2, nofollow
    .endif
    mv      a3, zero
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lbad
    mv      s2, a0
    output  connected
    mv      s4, zero
    lla     s5, buffer
.Lnext:
    .ifdef  speaker
    mv      s3, zero
.Linput:
    li      a0, STDIN
    add     a1, s5, s3
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Linput
    bltz    a0, .Lbad
    beqz    a0, .Lsend
    lbu     a0, 0(a1)
    li      t6, 10
    bne     a0, t6, .Ltake
    beqz    s4, .Lsend
    mv      s4, zero                # LF after a full chunk ends that line
    j       .Linput
.Ltake:
    mv      s4, zero
    addi    s3, s3, 1
    li      t6, capacity
    bltu    s3, t6, .Linput
    li      s4, 1
.Lsend:
    beqz    s3, .Ldone
    mv      a0, s2
    mv      a1, s5
    mv      a2, s3
    call    write_span
    bltz    a0, .Lbad
    .else
    mv      a0, s2
    mv      a1, s5
    li      a2, capacity
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lnext
    bltz    a0, .Lbad
    mv      s3, a0
    .endif
    output  prefix
# Always perform three divisions. Keep at least the units digit.
    mv      a0, s3
    lla     a1, digits+3
    li      a2, 3
    li      a3, 10
.Ldivide:
    divu    a4, a0, a3
    remu    a5, a0, a3
    addi    a5, a5, '0'
    addi    a1, a1, -1
    sb      a5, 0(a1)
    mv      a0, a4
    addi    a2, a2, -1
    bne     a2, zero, .Ldivide
    li      a2, 3
.Lskip:
    lbu     a0, 0(a1)
    li      t6, '0'
    bne     a0, t6, .Lprint
    addi    a1, a1, 1
    addi    a2, a2, -1
    li      t6, 1
    bgtu    a2, t6, .Lskip
.Lprint:
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    output  suffix
    .ifndef speaker
    output  buffer, s3
    output  ending
    beqz    s3, .Ldone
    .endif
    j       .Lnext
.Ldone:
    mv      a0, s2
    li      a7, SYS_CLOSE
    ecall
    bnez    a0, .Lbad
    mv      s3, zero
    j       .Lcleanup
.Lbad:
    li      s3, 1
.Lcleanup:
    beqz    s1, .Lexit
    li      a0, AT_FDCWD
    lla     a1, filename
    mv      a2, zero
    li      a7, SYS_UNLINKAT
    ecall
    beqz    a0, .Lexit
    li      s3, 1
.Lexit:
    mv      a0, s3
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
