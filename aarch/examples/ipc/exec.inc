// =============================================================================
// Project:      asm-linux-maintenance
// File:         exec.inc
// Description:  Resolve a sibling relative to the launcher and exec in a child.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SYS_EXECVE, 221
    .equ    SYS_READLINKAT, 78
    .equ    SIGCHLD, 17
    .equ    AT_FDCWD, -100
    .equ    PATH_LIMIT, 4096
    .section .rodata
self:
    .asciz  "/proc/self/exe"
fork_error:
    .ascii  "fork error\n"
    .equ    FORK_LEN, .-fork_error
wait_error:
    .ascii  "wait4 error\n"
    .equ    WAIT_LEN, .-wait_error
exec_error:
    .ascii  "execve error\n"
    .equ    EXEC_LEN, .-exec_error

    .section .bss
path:
    .skip   PATH_LIMIT + filename_len

    .section .text
    .p2align 2
// Linux entry, no arguments. Use clone with SIGCHLD and separate memory
// for fork semantics. Parent reaps exactly this child and propagates its
// status. Clone or wait failure exits 1. Failed child setup exits 127.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #SIGCHLD
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfork_error
    cbz     x0, .Lchild
    bl      wait_child
    tbnz    x0, #63, .Lwait_error
    tst     w1, #127
    b.ne    .Lwait_error
    ubfx    w0, w1, #8, #8
    b       .Lexit
.Lchild:
    mov     x0, #AT_FDCWD
    adr     x1, self
    adr     x2, path
    mov     x3, #PATH_LIMIT
    mov     x8, #SYS_READLINKAT
    svc     #0
    cmp     x0, #PATH_LIMIT         // Reject errors and truncation
    b.hs    .Lexec_error
    add     x3, x2, x0
.Lslash:
    cmp     x3, x2
    b.eq    .Lexec_error
    ldrb    w4, [x3, #-1]!
    cmp     w4, #'/'
    b.ne    .Lslash
    add     x3, x3, #1
    adr     x4, filename
.Lcopy:
    ldrb    w5, [x4], #1
    strb    w5, [x3], #1
    cbnz    w5, .Lcopy
    vectors                         // x1 argv, x2 envp, sp remains aligned
    adr     x0, path
    mov     x8, #SYS_EXECVE
    svc     #0
.Lexec_error:
    adr     x1, exec_error
    mov     x2, #EXEC_LEN
    mov     w19, #127
    b       .Lreport
.Lfork_error:
    adr     x1, fork_error
    mov     x2, #FORK_LEN
    b       .Lbad
.Lwait_error:
    adr     x1, wait_error
    mov     x2, #WAIT_LEN
.Lbad:
    mov     w19, #1
.Lreport:
    mov     x0, #2
    bl      write_span
    mov     w0, w19
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
