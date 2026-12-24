# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Restart a line read after the SIGINT handler returns.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. 64-bit version dated 28 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig

    .include "linux.inc"
    .equ    SIGINT, 2
    .equ    SA_RESTART, 0x10000000
    .equ    capacity, 200

    .section .rodata
prompt:
    .ascii  "Enter a string:\n"
prompt_end:
answer:
    .ascii  "You entered: "
answer_end:
notice:
    .ascii  "\nAhhh! SIGINT!\n"
notice_end:
failure:
    .ascii  "sigaction error, terminating program.\n"
failure_end:
interrupted:
    .ascii  "Interrupted system call\n"
interrupted_end:

    .section .bss
buffer:
    .skip   capacity

    .section .text
    .p2align 2
# Linux entry. Retain up to 199 bytes and a newline. Report any
# unexpected EINTR separately from a registration error. Exit 1 on error.
    .global _start
    .type   _start, @function
_start:
    li      a0, SIGINT
    lla     a1, handler
    li      a2, SA_RESTART
    call    install_signal
    bnez    a0, .Lerror
    li      a0, STDOUT
    lla     a1, prompt
    lla     a2, prompt_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
    lla     s1, buffer
    mv      s2, zero
.Lread:
    li      a0, STDIN
    add     a1, s1, s2
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Linterrupted
    bltz    a0, .Lbad
    beqz    a0, .Leof
    lbu     a0, 0(a1)
    li      t6, 10
    beq     a0, t6, .Lanswer
    li      t6, capacity-1
    bgeu    s2, t6, .Lread          # Drain excess in the final slot
    addi    s2, s2, 1
    j       .Lread
.Leof:
    beqz    s2, .Lok
.Lanswer:
    li      a0, 10
    add     t0, s1, s2
    sb      a0, 0(t0)
    addi    s2, s2, 1
    li      a0, STDOUT
    lla     a1, answer
    lla     a2, answer_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
.Lecho:
    li      a0, STDOUT
    mv      a1, s1
    li      a2, 1
    call    write_span
    bltz    a0, .Lbad
    addi    s1, s1, 1
    addi    s2, s2, -1
    bne     s2, zero, .Lecho
.Lok:
    mv      a0, zero
    j       .Lexit
.Linterrupted:
    lla     a1, interrupted
    lla     a2, interrupted_end
    sub     a2, a2, a1
    j       .Lreport
.Lerror:
    lla     a1, failure
    lla     a2, failure_end
    sub     a2, a2, a1
.Lreport:
    li      a0, 2
    call    write_span
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# SIGINT in a0. Preserve the kernel trampoline address across the
# syscall-only writer. The trampoline restores the interrupted context.
    .type   handler, @function
handler:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    li      a0, STDOUT
    lla     a1, notice
    lla     a2, notice_end
    sub     a2, a2, a1
    call    write_span
    ld      ra, 8(sp)
    addi    sp, sp, 16
    bltz    a0, .Lbad
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
