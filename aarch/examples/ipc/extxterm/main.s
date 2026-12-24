// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Redirect stderr to a PTY discovered over a private FIFO.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// The ExtXTerm project credits Evan Teran's edb debugger.

    .include "linux.inc"
    .equ    SYS_DUP3, 24
    .equ    SYS_MKNODAT, 33
    .equ    SYS_UNLINKAT, 35
    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_PPOLL, 73
    .equ    SYS_KILL, 129
    .equ    SYS_CLONE, 220
    .equ    SYS_EXECVE, 221
    .equ    SIGCHLD, 17
    .equ    AT_FDCWD, -100
    .equ    fifo_mode, 010600
    .equ    fifo_flags, 0x80802         // O_CLOEXEC | O_NONBLOCK | O_RDWR
    .equ    tty_flags, 0x8101          // O_NOFOLLOW | O_NOCTTY | O_WRONLY

    .section .rodata
fifo:
    .asciz  "xterm_fifo"
tty:
    .asciz  "/usr/bin/tty"
xterm:
    .asciz  "/usr/bin/xterm"
face:
    .asciz  "-fa"
font:
    .asciz  "DejaVu Sans Mono"
size:
    .asciz  "-fs"
points:
    .asciz  "11"
hold:
    .asciz  "-hold"
title:
    .asciz  "-title"
name:
    .asciz  "TERMINAL"
execute:
    .asciz  "-e"
shell:
    .asciz  "/bin/sh"
option:
    .asciz  "-c"
script:
    .asciz  "/usr/bin/tty > xterm_fifo"
path:
    .asciz  "PATH=/bin:/usr/bin"
display_key:
    .ascii  "DISPLAY=:"
prefix:
    .ascii  "/dev/pts/"
    .equ    prefix_len, .-prefix
err_text:
    .ascii  "stderr: message received\n"
    .equ    err_len, .-err_text
out_text:
    .ascii  "stdout: message received\n"
    .equ    out_len, .-out_text

    .section .data
pollfd:
    .long   0
    .short  1, 0                        // POLLIN and revents
    .section .bss
buffer:
    .skip   64

    .macro  argument label
    adr     x0, \label
    str     x0, [x1], #8
    .endm
    .section .text
    .p2align 2
    .ifndef use_main
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    add     x1, sp, #8
    bl      main
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start
    .endif

// main takes argc w0 and argv x1. Return 0 after redirecting stderr
// or 1 on error. Use a private empty directory. Clobber volatile registers.
    .global main
    .type   main, %function
main:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, xzr
    cmp     w0, #2
    b.lo    .Lbad
    ldr     x2, [x1, #8]
    ldrb    w3, [x2]
    cmp     w3, #'-'
    b.ne    .Lbad
    ldrb    w3, [x2, #1]
    cbz     w3, .Lbad
    ldrb    w4, [x2, #2]
    cbnz    w4, .Lbad
    cmp     w0, #2
    b.ne    .Ldisplay
    cmp     w3, #'p'
    b.ne    .Lbad
    b       .Lcreate
.Ldisplay:
    cmp     w0, #3
    b.ne    .Lbad
    cmp     w3, #'x'
    b.ne    .Lbad
    ldr     x19, [x1, #16]
    mov     x1, x19
    adr     x2, display_key
    mov     w3, #9
.Lmatch:
    ldrb    w4, [x1], #1
    ldrb    w5, [x2], #1
    cmp     w4, w5
    b.ne    .Lbad
    subs    w3, w3, #1
    b.ne    .Lmatch
.Lnumber:
    ldrb    w4, [x1], #1
    sub     w4, w4, #'0'
    cmp     w4, #9
    b.hi    .Lbad
    ldrb    w4, [x1]
    cbnz    w4, .Lnumber
.Lcreate:
    mov     x0, #AT_FDCWD
    adr     x1, fifo
    mov     w2, #fifo_mode
    mov     x3, xzr
    mov     x8, #SYS_MKNODAT
    svc     #0
    cbnz    x0, .Lbad               // Never unlink a colliding path
    mov     w22, #1
    mov     x0, #AT_FDCWD
    adr     x1, fifo
    mov     w2, #fifo_flags & 0xffff
    movk    w2, #fifo_flags >> 16, lsl #16
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lunlink
    mov     w20, w0
    adr     x1, pollfd
    str     w20, [x1]
    mov     x0, #SIGCHLD
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lclose
    cbz     x0, .Lchild
    mov     x21, x0
    mov     x0, #3
    stp     x0, xzr, [sp, #64]      // ppoll updates the remaining time
    adr     x0, pollfd
    mov     x1, #1
    add     x2, sp, #64
    mov     x3, xzr
    mov     x4, #8
    mov     x8, #SYS_PPOLL
    svc     #0
    cmp     x0, #1
    b.ne    .Labort
    mov     w0, w20
    adr     x1, buffer
    mov     x2, #64
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #prefix_len+2
    b.lt    .Labort
    add     x23, x1, x0
    ldrb    w0, [x23, #-1]!
    cmp     w0, #10
    b.ne    .Labort
    strb    wzr, [x23]
    adr     x2, prefix
    mov     w3, #prefix_len
.Lprefix:
    ldrb    w4, [x1], #1
    ldrb    w5, [x2], #1
    cmp     w4, w5
    b.ne    .Labort
    subs    w3, w3, #1
    b.ne    .Lprefix
.Ldigit:
    ldrb    w4, [x1], #1
    sub     w4, w4, #'0'
    cmp     w4, #9
    b.hi    .Labort
    cmp     x1, x23
    b.lo    .Ldigit
    mov     x0, #AT_FDCWD
    adr     x1, buffer
    mov     w2, #tty_flags
    mov     x3, xzr
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Labort
    cmp     w0, #2
    b.eq    .Lwrite
    mov     w24, w0
    mov     w1, #2
    mov     w2, wzr
    mov     x8, #SYS_DUP3
    svc     #0
    mov     x23, x0
    mov     w0, w24
    mov     x8, #SYS_CLOSE
    svc     #0
    tbnz    x23, #63, .Labort
.Lwrite:
    mov     w0, #2
    adr     x1, err_text
    mov     x2, #err_len
    bl      write_span
    tbnz    x0, #63, .Labort
    mov     w0, #STDOUT
    adr     x1, out_text
    mov     x2, #out_len
    bl      write_span
    tbnz    x0, #63, .Labort
    mov     w22, wzr
    b       .Ljoin
.Labort:
    mov     x0, x21                 // Only our unreaped child
    mov     w1, #9
    mov     x8, #SYS_KILL
    svc     #0
.Ljoin:
    mov     x0, x21
    bl      wait_child
    cmp     x0, x21
    b.ne    .Lfailed
    cbz     w1, .Lclose
.Lfailed:
    mov     w22, #1
.Lclose:
    mov     w0, w20
    mov     x8, #SYS_CLOSE
    svc     #0
.Lunlink:
    mov     x0, #AT_FDCWD
    adr     x1, fifo
    mov     x2, xzr
    mov     x8, #SYS_UNLINKAT
    svc     #0
    cbnz    x0, .Lbad
    mov     w0, w22
    b       .Lreturn
.Lbad:
    mov     w0, #1
.Lreturn:
    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x23, x24, [sp, #48]
    ldp     x29, x30, [sp], #80
    ret
.Lchild:
    sub     sp, sp, #128            // Thirteen argv slots and three envp slots
    cbnz    x19, .Lxterm
    mov     w0, w20
    mov     w1, #STDOUT
    mov     w2, wzr
    mov     x8, #SYS_DUP3
    svc     #0
    tbnz    x0, #63, .Lchild_error
    adr     x0, tty
    stp     x0, xzr, [sp]
    add     x2, sp, #8
    b       .Lexec
.Lxterm:
    mov     x1, sp
    argument xterm
    argument face
    argument font
    argument size
    argument points
    argument hold
    argument title
    argument name
    argument execute
    argument shell
    argument option
    argument script
    str     xzr, [x1], #8
    mov     x2, x1
    adr     x0, path
    stp     x19, x0, [x1]
    str     xzr, [x1, #16]
.Lexec:
    ldr     x0, [sp]
    mov     x1, sp
    mov     x8, #SYS_EXECVE
    svc     #0
.Lchild_error:
    mov     w0, #1
    mov     x8, #SYS_EXIT
    svc     #0
    .size   main, .-main

    .section .note.GNU-stack,"",%progbits
