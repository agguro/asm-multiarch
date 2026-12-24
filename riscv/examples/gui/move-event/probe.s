# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Verify callback formatting with target libc and a text sink.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "main.s"
    .section .text.probe,"ax",@progbits
    .p2align 2
# Process entry. Supply synthetic state and a widget token. The harness
# compares all emitted strings and requires exit zero.
    .global probe
    .type   probe, @function
probe:
    li      a0, 17
    lla     a1, event
    call    geometry
    bnez    a0, .Lbad
    j       .Lsuccess
    .balign 8
event:
    .word   13, 0
    .quad   0
    .word   0, -75, 96, 402, 231, 0
.Lsuccess:
    mv      a0, zero
    call    exit
.Lbad:
    li      a0, 1
    call    exit
    .size   probe, .-probe

# Validate the token in a0 and print borrowed text a1 immediately.
    .type   gtk_window_set_title, @function
gtk_window_set_title:
    li      t6, 17
    bne     a0, t6, .Lbad
    mv      a0, a1
    tail    puts
    .size   gtk_window_set_title, .-gtk_window_set_title

    .section .note.GNU-stack,"",@progbits
