// =============================================================================
// Project:      asm-linux-maintenance
// File:         launch.inc
// Description:  Launch a fixed archive command with an empty environment.
// Memory Layout:
//   Reserve 48 bytes for up to four pointers and two null terminators.
//   Build backwards with x1 to keep SP aligned even between arguments.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SYS_EXECVE, 221
    .equ    SIGCHLD, 17
    .equ    STDERR, 2
    .section .rodata
fork_error:
    .ascii  "fork error\n"
    .equ    FORK_LEN, .-fork_error
wait_error:
    .ascii  "wait4 error\n"
    .equ    WAIT_LEN, .-wait_error
exec_error:
    .ascii  "execve error\n"
    .equ    EXEC_LEN, .-exec_error

    .macro  argument name
    adr     x0, \name
    str     x0, [x1, #-8]!
    .endm

    .section .text
    .p2align 2

// Process entry, no user arguments. Parent returns the utility status,
// 128 plus signal, or 1 for clone or wait failure. Child exits 127 on
// failed execve. Use only in an isolated synthetic working directory.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #SIGCHLD            // AArch64 fork equivalent via clone
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfork
    cbz     x0, .Lchild
    mov     x0, #WAIT_SELECTOR
    bl      wait_child
    tbnz    x0, #63, .Lwait
    and     w0, w1, #127
    cbnz    w0, .Lsignal
    ubfx    w0, w1, #8, #8
    b       .Lexit
.Lsignal:
    add     w0, w0, #128
    b       .Lexit
.Lchild:
    sub     sp, sp, #48
    add     x2, sp, #40
    str     xzr, [x2]               // Empty envp
    mov     x1, x2
    build_arguments
    adr     x0, command
    mov     x8, #SYS_EXECVE
    svc     #0
    add     sp, sp, #48
    adr     x1, exec_error
    mov     x2, #EXEC_LEN
    mov     w19, #127
    b       .Lreport
.Lfork:
    adr     x1, fork_error
    mov     x2, #FORK_LEN
    b       .Lfailure
.Lwait:
    adr     x1, wait_error
    mov     x2, #WAIT_LEN
.Lfailure:
    mov     w19, #1
.Lreport:
    mov     x0, #STDERR
    bl      write_span
    mov     w0, w19
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
