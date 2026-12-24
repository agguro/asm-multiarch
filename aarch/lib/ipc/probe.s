// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Check signal delivery, decimal formatting and child status.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
    .equ    ECHILD, 10
    .equ    CHILD_STATUS, 37
    .equ    SYS_GETPID, 172
    .equ    SYS_KILL, 129
    .equ    SIGUSR1, 10
    .equ    EINVAL, 22
    .section .bss
deliveries:
    .skip   1
    .section .rodata
expected:
    .ascii  "=18446744073709551615\n!"
    .equ    RECORD, .-expected
    .section .data
message:
    .ascii  "="
    .skip   21
    .ascii  "!"
    .section .text
    .p2align 2

// Process entry without arguments. Keep selector in x19 and PID in x20.
// Verify the raw status and ECHILD after reaping. Exit 1 on mismatch.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.eq    .Lkey
    mov     w0, wzr                 // Signal zero cannot have a handler
    adr     x1, handler
    mov     x2, xzr
    bl      install_signal
    cmn     x0, #EINVAL
    b.ne    .Lfail
    mov     w0, #SIGUSR1
    adr     x1, handler
    mov     x2, xzr
    bl      install_signal
    cbnz    x0, .Lfail
    mov     x8, #SYS_GETPID
    svc     #0
    cmp     x0, #0
    b.le    .Lfail
    mov     x19, x0
    mov     w20, #2
.Lraise:
    mov     x0, x19
    mov     w1, #SIGUSR1
    mov     x8, #SYS_KILL
    svc     #0
    cbnz    x0, .Lfail
    subs    w20, w20, #1
    b.ne    .Lraise
    adr     x1, deliveries
    ldrb    w0, [x1]
    cmp     w0, #2
    b.ne    .Lfail
    // Cross both register boundaries and check prefix and end guard.
    mov     x0, #-1
    adr     x1, message
    mov     x2, #1
    bl      decimal_line
    cmp     x2, #RECORD-1
    b.ne    .Lfail
    adr     x3, expected
.Lcheck:
    ldrb    w4, [x1, x2]
    ldrb    w5, [x3, x2]
    cmp     w4, w5
    b.ne    .Lfail
    subs    x2, x2, #1
    b.hs    .Lcheck
    mov     x19, #-1
.Lspawn:
    mov     x0, #SIGCHLD            // Separate address space, inherited stack
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfail
    cbz     x0, .Lchild
    mov     x20, x0
    cmp     x19, #1
    csel    x0, x20, x19, eq
    bl      wait_child
    cmp     x0, x20
    b.ne    .Lfail
    mov     w2, #CHILD_STATUS<<8
    cmp     w1, w2
    b.ne    .Lfail
    add     x19, x19, #1
    cmp     x19, #2
    b.lt    .Lspawn
    mov     x0, #-1
    bl      wait_child
    cmn     x0, #ECHILD
    b.ne    .Lfail
    cbnz    w1, .Lfail
    mov     w0, wzr
    b       .Lexit
.Lchild:
    mov     w0, #CHILD_STATUS
    b       .Lexit
.Lfail:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
.Lkey:
    ldr     x0, [sp, #16]
    mov     w1, #0xff
    bl      ipc_key
    str     x0, [sp, #-16]!
    mov     w0, #STDOUT
    mov     x1, sp
    mov     x2, #8
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, #8
    cset    w0, ne
    b       .Lexit
    .size   _start, .-_start

// Count self-directed SIGUSR1 deliveries and return to the trampoline.
    .type   handler, %function
handler:
    adr     x1, deliveries
    ldrb    w0, [x1]
    add     w0, w0, #1
    strb    w0, [x1]
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",%progbits
