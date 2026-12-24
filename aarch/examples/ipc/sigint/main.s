// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Restart a line read after the SIGINT handler returns.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. 64-bit version dated 28 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig

    .include "linux.inc"
    .equ    SIGINT, 2
    .equ    SA_RESTART, 0x10000000
    .equ    capacity, 200

    .section .rodata
prompt:
    .ascii  "Enter a string:\n"
    .equ    prompt_len, .-prompt
answer:
    .ascii  "You entered: "
    .equ    answer_len, .-answer
notice:
    .ascii  "\nAhhh! SIGINT!\n"
    .equ    notice_len, .-notice
failure:
    .ascii  "sigaction error, terminating program.\n"
    .equ    failure_len, .-failure
interrupted:
    .ascii  "Interrupted system call\n"
    .equ    interrupted_len, .-interrupted

    .section .bss
buffer:
    .skip   capacity

    .section .text
    .p2align 2
// Linux entry. Retain up to 199 bytes and a newline. Report any
// unexpected EINTR separately from a registration error. Exit 1 on error.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #SIGINT
    adr     x1, handler
    mov     x2, #SA_RESTART
    bl      install_signal
    cbnz    x0, .Lerror
    mov     w0, #STDOUT
    adr     x1, prompt
    mov     x2, #prompt_len
    bl      write_span
    tbnz    x0, #63, .Lbad
    adr     x19, buffer
    mov     x20, xzr
.Lread:
    mov     w0, #STDIN
    add     x1, x19, x20
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Linterrupted
    tbnz    x0, #63, .Lbad
    cbz     x0, .Leof
    ldrb    w0, [x1]
    cmp     w0, #10
    b.eq    .Lanswer
    cmp     x20, #capacity-1
    b.hs    .Lread                  // Drain excess in the final slot
    add     x20, x20, #1
    b       .Lread
.Leof:
    cbz     x20, .Lok
.Lanswer:
    mov     w0, #10
    strb    w0, [x19, x20]
    add     x20, x20, #1
    mov     w0, #STDOUT
    adr     x1, answer
    mov     x2, #answer_len
    bl      write_span
    tbnz    x0, #63, .Lbad
.Lecho:
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #1
    bl      write_span
    tbnz    x0, #63, .Lbad
    add     x19, x19, #1
    subs    x20, x20, #1
    b.ne    .Lecho
.Lok:
    mov     w0, wzr
    b       .Lexit
.Linterrupted:
    adr     x1, interrupted
    mov     x2, #interrupted_len
    b       .Lreport
.Lerror:
    adr     x1, failure
    mov     x2, #failure_len
.Lreport:
    mov     w0, #2
    bl      write_span
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// SIGINT in w0. Preserve the kernel trampoline address across the
// syscall-only writer. The trampoline restores the interrupted context.
    .type   handler, %function
handler:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     w0, #STDOUT
    adr     x1, notice
    mov     x2, #notice_len
    bl      write_span
    ldp     x29, x30, [sp], #16
    tbnz    x0, #63, .Lbad
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",%progbits
