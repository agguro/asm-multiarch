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
    .irp    state, 0, 1, 0
    li      a0, \state
    li      a1, 17
    call    toggle
    li      a0, \state
    call    tick
    li      t6, 1
    bne     a0, t6, .Lbad
    .endr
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

    .section .text.probe,"ax",@progbits
# Synthetic checkbox token is the state itself. Poison the context.
    .type   gtk_toggle_button_get_active, @function
gtk_toggle_button_get_active:
    mv      a1, zero
    ret
    .size   gtk_toggle_button_get_active, .-gtk_toggle_button_get_active

# The tick supplies a fixed literal with its own newline.
    .type   g_print, @function
g_print:
    tail    printf
    .size   g_print, .-g_print
