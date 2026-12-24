// =============================================================================
// Project:      asm-linux-maintenance
// File:         pipe.inc
// Description:  Create anonymous pipes and transfer fixed records.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_PIPE2, 59
    .equ    SYS_CLOSE, 57

    .section .bss
    .balign 4
reader:
    .skip   4
writer:
    .skip   4

    .macro  open_pipe
    adr     x0, reader
    mov     x1, xzr                 // No flags, matching pipe semantics
    mov     x8, #SYS_PIPE2
    svc     #0
    tbnz    x0, #63, .Lpipe_error
    .endm

    .macro  close_end descriptor
    ldr     w0, \descriptor
    mov     x8, #SYS_CLOSE
    svc     #0
    .endm

// Supply the descriptor in w0. Return the write_span result in x0.
    .macro  send label, length
    adr     x1, \label
    mov     x2, #\length
    bl      write_span
    .endm

// Fill one fixed record. Nonzero x0 means early EOF or read failure.
    .macro  receive label, length
    ldr     w0, reader
    adr     x1, \label
    mov     x2, #\length
    bl      read_exact
    .endm

    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
// Return the child PID in x19 in the parent. The child has a separate
// address space and inherited descriptors.
    .macro  fork_pipe
    mov     x0, #SIGCHLD
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfork_error
    cbz     x0, .Lchild
    mov     x19, x0
    .endm
