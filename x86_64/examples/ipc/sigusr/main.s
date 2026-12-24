# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report the PID once per second until SIGUSR1 arrives.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. 64-bit version dated 28 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig

    .equ    SYS_nanosleep, 35
    .equ    SYS_getpid, 39
    .equ    SYS_exit, 60
    .equ    SIGUSR1, 10
    .equ    SA_RESTART, 0x10000000
    .equ    EINTR, 4

    .section .rodata
interval:
    .quad   1, 0
working:
    .ascii  ": Working hard...\n"
    .equ    working_len, .-working
done:
    .ascii  "Done by SIGUSR1!\n"
    .equ    done_len, .-done
failure:
    .ascii  "sigaction error, terminating program.\n"
    .equ    failure_len, .-failure

    .section .data
received:
    .byte   0
report:
    .ascii  "PID "
    .equ    prefix_len, .-report
    .skip   21+working_len

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $SYS_getpid, %eax
    leaq    report(%rip), %rsi
    movl    $prefix_len, %edx
    syscall
    call    decimal_line
    leaq    -1(%rsi,%rdx), %rdi         # Replace the formatter's LF with the suffix
    leaq    working(%rip), %rsi
    movl    $working_len, %ecx
    rep movsb
    leaq    working_len-1(%rdx), %r12
    movl    $SIGUSR1, %edi
    leaq    handler(%rip), %rsi
    movl    $SA_RESTART, %edx
    call    install_signal
    testq   %rax, %rax
    js      .Lerror
.Lrepeat:
    movl    $1, %edi
    leaq    report(%rip), %rsi
    movq    %r12, %rdx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    cmpb    $0, received(%rip)
    jne     .Ldone
    leaq    interval(%rip), %rdi
    xorl    %esi, %esi
    movl    $SYS_nanosleep, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lcheck
    testq   %rax, %rax
    js      .Lbad
.Lcheck:
    cmpb    $0, received(%rip)
    je      .Lrepeat
.Ldone:
    movl    $1, %edi
    leaq    done(%rip), %rsi
    movl    $done_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
    call    write_span
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     handler
# Input:        edi = SIGUSR1.
# Output:       Set a byte flag for the main loop, then return to the restorer.
# Clobbers:     None.
    .type   handler, @function
handler:
    movb    $1, received(%rip)
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
