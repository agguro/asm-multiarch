# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Signal a zero divisor explicitly and exit or retry.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SIGFPE, 8
    .equ    SA_SIGINFO, 4
    .equ    SYS_GETPID, 172
    .equ    SYS_GETTID, 178
    .equ    SYS_TGKILL, 131
    .equ    si_code, 8
    .equ    SI_TKILL, -6
    .equ    uc_regs, 176             # Linux RV64 sigcontext begins with pc
    .equ    uc_operand, uc_regs+18*8    # s2 is register 18
    .equ    uc_pc, uc_regs

    .section .rodata
division:
    .ascii  "Division by zero error\n"
division_end:
failure:
    .ascii  "sigaction error, terminating program.\n"
failure_end:
    .ifdef  retry
normal:
    .ascii  "terminate program normally\n"
normal_end:
    .endif

    .section .text
    .p2align 2
# Linux entry. Include zero in the countdown. DIV returns -1 for
# a zero divisor on RISC-V 64, so explicitly signal only this thread.
    .global _start
    .type   _start, @function
_start:
    li      a0, SIGFPE
    lla     a1, handler
    li      a2, SA_SIGINFO
    call    install_signal
    bnez    a0, .Lerror
    li      s1, 10
.Lagain:
    mv      s2, s1
.Ldivide:
    div     a3, s2, s2
    bnez    s2, .Lcheck
    li      t6, -1
    bne     a3, t6, .Lbad
    li      a7, SYS_GETPID
    ecall
    mv      s3, a0
    li      a7, SYS_GETTID
    ecall
    mv      a1, a0
    mv      a0, s3
    li      a2, SIGFPE
    li      a7, SYS_TGKILL
    ecall
.Lresume:
    bnez    a0, .Lbad
    li      t6, 1
    bne     s2, t6, .Lbad
    j       .Ldivide
.Lcheck:
    li      t6, 1
    bne     a3, t6, .Lbad
    addi    s1, s1, -1
    bge     s1, zero, .Lagain
    .ifdef  retry
    li      a0, STDOUT
    lla     a1, normal
    lla     a2, normal_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
    .endif
.Lok:
    mv      a0, zero
    j       .Lexit
.Lerror:
    li      a0, 2
    lla     a1, failure
    lla     a2, failure_end
    sub     a2, a2, a1
    call    write_span
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Handler receives signal a0, siginfo a1 and Linux ucontext a2.
# Check the saved PC and operand before reporting. Retry mode changes
# the saved s2 only. The kernel trampoline restores the register set.
    .type   handler, @function
handler:
    li      t6, SIGFPE
    bne     a0, t6, .Lbad
    lw      a3, si_code(a1)
    li      t6, SI_TKILL
    bne     a3, t6, .Lbad
    ld      a3, uc_pc(a2)
    lla     a4, .Lresume
    bne     a3, a4, .Lbad
    ld      a3, uc_operand(a2)
    bnez    a3, .Lbad
    .ifdef  retry
    li      a3, 1
    sd      a3, uc_operand(a2)
    .endif
    addi    sp, sp, -16
    sd      ra, 8(sp)
    li      a0, 2
    lla     a1, division
    lla     a2, division_end
    sub     a2, a2, a1
    call    write_span
    ld      ra, 8(sp)
    addi    sp, sp, 16
    bltz    a0, .Lbad
    .ifdef  retry
    ret
    .else
    j       .Lok
    .endif
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
