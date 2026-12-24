// =============================================================================
// Project:      asm-linux-maintenance
// File:         pipeline.inc
// Description:  Connect ls to wc -l with a supervised anonymous pipe.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. Original 64-bit version 24 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .equ    SYS_DUP3, 24
    .equ    SYS_EXECVE, 221
    .section .rodata
list:
    .asciz  "/bin/ls"
count:
    .asciz  "/usr/bin/wc"
lines:
    .asciz  "-l"
exec_error:
    .ascii  "execve error\n"
    .equ    exec_len, .-exec_error
pipe_error:
    .ascii  "pipe error\n"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "fork error\n"
    .equ    fork_len, .-fork_error

    .section .text
    .p2align 2
// Linux entry. Supervise two children and return 1 if either fails.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    fork_pipe
    mov     x0, #SIGCHLD
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lsecond_error
    cbz     x0, .Lcount
    mov     x20, x0
    close_end reader
    close_end writer
    mov     x0, x19
    bl      wait_child
    lsr     x21, x0, #63
    orr     w21, w21, w1
    mov     x0, x20
    bl      wait_child
    tbnz    x0, #63, .Lbad
    cbnz    w1, .Lbad
    cbnz    w21, .Lbad
    b       .Lok
.Lsecond_error:
    close_end reader
    close_end writer
    mov     x0, x19
    bl      wait_child
    b       .Lfork_error
.Lchild:
    close_end reader
    ldr     w19, writer
    mov     w1, #STDOUT
    adr     x20, list
    stp     x20, xzr, [sp, #-16]!
    add     x21, sp, #8             // Empty envp shares the argv terminator
    b       .Lredirect
.Lcount:
    close_end writer
    ldr     w19, reader
    mov     w1, #STDIN
    adr     x20, count
    adr     x2, lines
    stp     x20, x2, [sp, #-32]!
    str     xzr, [sp, #16]
    add     x21, sp, #16
.Lredirect:
    cmp     w19, w1                 // dup3 rejects identical descriptors
    b.eq    .Lexec
    mov     w0, w19
    mov     w2, wzr
    mov     x8, #SYS_DUP3
    svc     #0
    tbnz    x0, #63, .Lexec_error
    mov     w0, w19
    mov     x8, #SYS_CLOSE
    svc     #0
.Lexec:
    mov     x0, x20
    mov     x1, sp
    mov     x2, x21
    mov     x8, #SYS_EXECVE
    svc     #0
.Lexec_error:
    mov     w0, #2
    send    exec_error, exec_len
    b       .Lbad
