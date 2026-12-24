# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report the PID once per second until SIGUSR1 arrives.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. 64-bit version dated 28 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig

    .include "linux.inc"
    .equ    SYS_NANOSLEEP, 101
    .equ    SYS_GETPID, 172
    .equ    SIGUSR1, 10
    .equ    SA_RESTART, 0x10000000

    .section .rodata
    .balign 8
interval:
    .quad   1, 0
working:
    .ascii  ": Working hard...\n"
working_end:
    .equ    working_len, .-working
done:
    .ascii  "Done by SIGUSR1!\n"
done_end:
failure:
    .ascii  "sigaction error, terminating program.\n"
failure_end:

    .section .data
received:
    .byte   0
report:
    .ascii  "PID "
report_end:
    .skip   21+working_len

    .section .text
    .p2align 2
# Linux entry. Cache the PID report once in process-local storage.
# Repeat until the handler sets its flag. Return 1 on syscall failure.
    .global _start
    .type   _start, @function
_start:
    li      a7, SYS_GETPID
    ecall
    lla     a1, report
    lla     a2, report_end
    sub     a2, a2, a1
    call    decimal_line
    addi    a2, a2, -1              # Replace the formatter's newline
    lla     a3, working_end
    lla     t0, working
    sub     a3, a3, t0
    add     s1, a2, a3
    add     a1, a1, a2
    mv      a2, t0
.Lappend:
    lbu     a4, 0(a2)
    addi    a2, a2, 1
    sb      a4, 0(a1)
    addi    a1, a1, 1
    addi    a3, a3, -1
    bne     a3, zero, .Lappend
    li      a0, SIGUSR1
    lla     a1, handler
    li      a2, SA_RESTART
    call    install_signal
    bnez    a0, .Lerror
    lla     s2, received
.Lrepeat:
    li      a0, STDOUT
    lla     a1, report
    mv      a2, s1
    call    write_span
    bltz    a0, .Lbad
    lbu     a0, 0(s2)
    bnez    a0, .Ldone
    lla     a0, interval
    mv      a1, zero
    li      a7, SYS_NANOSLEEP
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lcheck
    bltz    a0, .Lbad
.Lcheck:
    lbu     a0, 0(s2)
    beqz    a0, .Lrepeat
.Ldone:
    li      a0, STDOUT
    lla     a1, done
    lla     a2, done_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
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

# SIGUSR1 in a0. Set a single byte using volatile a0 and a1. The
# kernel trampoline restores the interrupted register state.
    .type   handler, @function
handler:
    lla     a1, received
    li      a0, 1
    sb      a0, 0(a1)
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
