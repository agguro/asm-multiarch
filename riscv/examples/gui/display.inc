# =============================================================================
# Project:      asm-linux-maintenance
# File:         display.inc
# Description:  Construct a synthetic LP64 Display without opening sockets.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
selector:
    .asciz  "SCREEN"
    .section .bss
    .balign 8
display:
    .skip   240
screens:
    .skip   256
    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, @function
\name:
    .endm

# XOpenDisplay accepts NULL only. SCREEN selects a populated slot at
# index 0 or 1. M requests monochrome on screen zero. Return NULL when
# unset. The test owns all storage. LP64D volatile state changes.
    entry   XOpenDisplay
    bnez    a0, .Linvalid
    addi    sp, sp, -16
    sd      ra, 8(sp)
    lla     a0, selector
    call    getenv
    ld      ra, 8(sp)
    addi    sp, sp, 16
    beqz    a0, .Lreturn
    lbu     a1, 0(a0)
    li      t6, '1'
    xor     a2, a1, t6
    seqz    a2, a2
    lla     a0, display
    li      a3, 27
    sw      a3, 16(a0)
    sw      a2, 224(a0)
    lla     a3, screens
    sd      a3, 232(a0)
    slli    t0, a2, 7
    add     a3, a3, t0
    li      a4, 301
    sd      a4, 16(a3)              # Root
    li      a4, 302
    sd      a4, 72(a3)              # Default GC
    li      a4, 303
    sd      a4, 88(a3)              # White
    li      a4, 304
    sd      a4, 96(a3)              # Black
    li      a4, 640
    li      a5, 480
    li      a6, 24
    bnez    a2, .Lsecond
    li      t6, 'M'
    bne     a1, t6, .Lgeometry
    li      a6, 1
    j       .Lgeometry
.Lsecond:
    li      a4, 800
    li      a5, 600
    li      a6, 16
.Lgeometry:
    sw      a4, 24(a3)
    sw      a5, 28(a3)
    sw      a6, 56(a3)
.Lreturn:
    ret
.Linvalid:
    ebreak
    .size   XOpenDisplay, .-XOpenDisplay

# Emit a close marker so the harness can distinguish early exit.
    entry   XCloseDisplay
    lla     a1, display
    bne     a0, a1, .Linvalid
    li      a0, 2
    lla     a1, selector
    li      a2, 1
    li      a7, 64                  # Linux write
    ecall
    mv      a0, zero
    ret
    .size   XCloseDisplay, .-XCloseDisplay
