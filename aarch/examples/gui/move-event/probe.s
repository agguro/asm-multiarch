// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Verify callback formatting with target libc and a text sink.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "main.s"
    .section .text.probe,"ax",%progbits
    .p2align 2
// Process entry. Supply synthetic state and a widget token. The harness
// compares all emitted strings and requires exit zero.
    .global probe
    .type   probe, %function
probe:
    mov     x0, #17
    adr     x1, event
    bl      geometry
    cbnz    w0, .Lbad
    b       .Lsuccess
    .balign 8
event:
    .word   13, 0
    .quad   0
    .word   0, -75, 96, 402, 231, 0
.Lsuccess:
    mov     w0, wzr
    bl      exit
.Lbad:
    mov     w0, #1
    bl      exit
    .size   probe, .-probe

// Validate the token in x0 and print borrowed text x1 immediately.
    .type   gtk_window_set_title, %function
gtk_window_set_title:
    cmp     x0, #17
    b.ne    .Lbad
    mov     x0, x1
    b       puts
    .size   gtk_window_set_title, .-gtk_window_set_title

    .section .note.GNU-stack,"",%progbits
