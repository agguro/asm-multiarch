// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Signal a zero divisor explicitly and exit or retry.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SIGFPE, 8
    .equ    SA_SIGINFO, 4
    .equ    SYS_GETPID, 172
    .equ    SYS_GETTID, 178
    .equ    SYS_TGKILL, 131
    .equ    si_code, 8
    .equ    SI_TKILL, -6
    .equ    uc_regs, 176+8
    .equ    uc_operand, uc_regs+20*8
    .equ    uc_pc, uc_regs+32*8

    .section .rodata
division:
    .ascii  "Division by zero error\n"
    .equ    division_len, .-division
failure:
    .ascii  "sigaction error, terminating program.\n"
    .equ    failure_len, .-failure
    .ifdef  retry
normal:
    .ascii  "terminate program normally\n"
    .equ    normal_len, .-normal
    .endif

    .section .text
    .p2align 2
// Linux entry. Include zero in the countdown. SDIV returns zero for
// a zero divisor on AArch64, so explicitly signal only this thread.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #SIGFPE
    adr     x1, handler
    mov     x2, #SA_SIGINFO
    bl      install_signal
    cbnz    x0, .Lerror
    mov     x19, #10
.Lagain:
    mov     x20, x19
.Ldivide:
    sdiv    x3, x20, x20
    cbnz    x20, .Lcheck
    cbnz    x3, .Lbad
    mov     x8, #SYS_GETPID
    svc     #0
    mov     x21, x0
    mov     x8, #SYS_GETTID
    svc     #0
    mov     x1, x0
    mov     x0, x21
    mov     w2, #SIGFPE
    mov     x8, #SYS_TGKILL
    svc     #0
.Lresume:
    cbnz    x0, .Lbad
    cmp     x20, #1                 // Only a repaired operand may retry
    b.ne    .Lbad
    b       .Ldivide
.Lcheck:
    cmp     x3, #1
    b.ne    .Lbad
    subs    x19, x19, #1
    b.ge    .Lagain
    .ifdef  retry
    mov     w0, #STDOUT
    adr     x1, normal
    mov     x2, #normal_len
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endif
.Lok:
    mov     w0, wzr
    b       .Lexit
.Lerror:
    mov     w0, #2
    adr     x1, failure
    mov     x2, #failure_len
    bl      write_span
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Handler receives signal w0, siginfo x1 and Linux ucontext x2.
// Check the saved PC and operand before reporting. Retry mode changes
// the saved x20 only. The kernel trampoline restores the register set.
    .type   handler, %function
handler:
    cmp     w0, #SIGFPE
    b.ne    .Lbad
    ldr     w3, [x1, #si_code]
    cmn     w3, #-SI_TKILL
    b.ne    .Lbad
    ldr     x3, [x2, #uc_pc]
    adr     x4, .Lresume
    cmp     x3, x4
    b.ne    .Lbad
    ldr     x3, [x2, #uc_operand]
    cbnz    x3, .Lbad
    .ifdef  retry
    mov     x3, #1
    str     x3, [x2, #uc_operand]
    .endif
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     w0, #2
    adr     x1, division
    mov     x2, #division_len
    bl      write_span
    ldp     x29, x30, [sp], #16
    tbnz    x0, #63, .Lbad
    .ifdef  retry
    ret
    .else
    b       .Lok
    .endif
    .size   handler, .-handler

    .section .note.GNU-stack,"",%progbits
