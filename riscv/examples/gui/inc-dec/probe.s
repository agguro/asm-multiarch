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
    .irp    operation, refresh, Increase, Decrease, Decrease
    li      a1, 17
    call    \operation
    .endr
    lla     a0, .Lcount
    li      a2, 0x7fffffffffffffff
    sd      a2, 0(a0)
    li      a1, 17
    call    Increase
    li      a1, 17
    call    Decrease
    mv      a0, zero
    call    exit
.Lbad:
    li      a0, 1
    call    exit
    .size   probe, .-probe

# Validate the token in a0 and print borrowed text a1 immediately.
    .type   gtk_label_set_text, @function
gtk_label_set_text:
    li      t6, 17
    bne     a0, t6, .Lbad
    mv      a0, a1
    tail    puts
    .size   gtk_label_set_text, .-gtk_label_set_text

    .section .note.GNU-stack,"",@progbits
