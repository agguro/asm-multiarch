// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Report the PID once per second until SIGUSR1 arrives.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. 64-bit version dated 28 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig

    .include "linux.inc"
    .equ    SYS_NANOSLEEP, 101
    .equ    SYS_GETPID, 172
    .equ    SIGUSR1, 10
    .equ    SA_RESTART, 0x10000000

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
    .p2align 2
// Linux entry. Cache the PID report once in process-local storage.
// Repeat until the handler sets its flag. Return 1 on syscall failure.
    .global _start
    .type   _start, %function
_start:
    mov     x8, #SYS_GETPID
    svc     #0
    adr     x1, report
    mov     x2, #prefix_len
    bl      decimal_line
    sub     x2, x2, #1              // Replace the formatter's newline
    add     x19, x2, #working_len
    add     x1, x1, x2
    adr     x2, working
    mov     w3, #working_len
.Lappend:
    ldrb    w4, [x2], #1
    strb    w4, [x1], #1
    subs    w3, w3, #1
    b.ne    .Lappend
    mov     w0, #SIGUSR1
    adr     x1, handler
    mov     x2, #SA_RESTART
    bl      install_signal
    cbnz    x0, .Lerror
    adr     x20, received
.Lrepeat:
    mov     w0, #STDOUT
    adr     x1, report
    mov     x2, x19
    bl      write_span
    tbnz    x0, #63, .Lbad
    ldrb    w0, [x20]
    cbnz    w0, .Ldone
    adr     x0, interval
    mov     x1, xzr
    mov     x8, #SYS_NANOSLEEP
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lcheck
    tbnz    x0, #63, .Lbad
.Lcheck:
    ldrb    w0, [x20]
    cbz     w0, .Lrepeat
.Ldone:
    mov     w0, #STDOUT
    adr     x1, done
    mov     x2, #done_len
    bl      write_span
    tbnz    x0, #63, .Lbad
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

// SIGUSR1 in w0. Set a single byte using volatile x0 and x1. The
// kernel trampoline restores the interrupted register state.
    .type   handler, %function
handler:
    adr     x1, received
    mov     w0, #1
    strb    w0, [x1]
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",%progbits
