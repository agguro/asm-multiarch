# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Verify the actual status callback using target snprintf.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "main.s"
    .section .rodata
long_label:
    .fill   241, 1, 65
    .byte   0
    .section .text.probe,"ax",@progbits
    .p2align 2
# Process entry. Simulate both buttons and a 256-character formatted
# message which must be suppressed. The test compares complete output.
    .global probe
    .type   probe, @function
probe:
    lla     a0, .Lcontext_id
    li      a1, 93
    sw      a1, 0(a0)
    .irp    label, .Lok, .Lapply, long_label
    lla     a0, \label
    li      a1, 17
    call    pressed
    .endr
    mv      a0, zero
    call    exit
    .size   probe, .-probe

# Test buttons are their own label pointers. Invalidate volatile a1.
    .type   gtk_button_get_label, @function
gtk_button_get_label:
    mv      a1, zero
    ret
    .size   gtk_button_get_label, .-gtk_button_get_label

# a0 synthetic bar, a1 context and a2 text. Print accepted messages only.
    .type   gtk_statusbar_push, @function
gtk_statusbar_push:
    li      t6, 17
    bne     a0, t6, .Lbad
    li      t6, 93
    bne     a1, t6, .Lbad
    mv      a0, a2
    tail    puts
.Lbad:
    li      a0, 1
    call    exit
    .size   gtk_statusbar_push, .-gtk_statusbar_push

    .section .note.GNU-stack,"",@progbits
