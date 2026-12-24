# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Redirect stderr to a PTY discovered over a private FIFO.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# The ExtXTerm project credits Evan Teran's edb debugger.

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
    .equ    fifo_flags, 0x80802     # O_CLOEXEC | O_NONBLOCK | O_RDWR
    .equ    tty_flags, 0x20101       # O_NOFOLLOW | O_NOCTTY | O_WRONLY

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
    .equ    prefix_len, 9
err_text:
    .ascii  "stderr: message received\n"
err_end:
out_text:
    .ascii  "stdout: message received\n"
out_end:

    .section .data
    .balign 4
pollfd:
    .long   0
    .short  1, 0                    # POLLIN and revents
    .section .bss
buffer:
    .skip   64

    .macro  argument label
    lla     a0, \label
    sd      a0, 0(a1)
    addi    a1, a1, 8
    .endm
    .section .text
    .p2align 2
    .ifndef use_main
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    addi    a1, sp, 8
    call    main
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start
    .endif

# main takes argc a0 and argv a1. Return 0 after redirecting stderr
# or 1 on error. Use a private empty directory. Clobber volatile registers.
    .global main
    .type   main, @function
main:
    addi    sp, sp, -80
    sd      s11, 0(sp)
    sd      ra, 8(sp)
    mv      s11, sp
    sd      s1, 16(sp)
    sd      s2, 24(sp)
    sd      s3, 32(sp)
    sd      s4, 40(sp)
    sd      s5, 48(sp)
    sd      s6, 56(sp)
    mv      s1, zero
    li      t6, 2
    bltu    a0, t6, .Lbad
    ld      a2, 8(a1)
    lbu     a3, 0(a2)
    li      t6, '-'
    bne     a3, t6, .Lbad
    lbu     a3, 1(a2)
    beqz    a3, .Lbad
    lbu     a4, 2(a2)
    bnez    a4, .Lbad
    li      t6, 2
    bne     a0, t6, .Ldisplay
    li      t6, 'p'
    bne     a3, t6, .Lbad
    j       .Lcreate
.Ldisplay:
    li      t6, 3
    bne     a0, t6, .Lbad
    li      t6, 'x'
    bne     a3, t6, .Lbad
    ld      s1, 16(a1)
    mv      a1, s1
    lla     a2, display_key
    li      a3, 9
.Lmatch:
    lbu     a4, 0(a1)
    addi    a1, a1, 1
    lbu     a5, 0(a2)
    addi    a2, a2, 1
    bne     a4, a5, .Lbad
    addi    a3, a3, -1
    bne     a3, zero, .Lmatch
.Lnumber:
    lbu     a4, 0(a1)
    addi    a1, a1, 1
    addi    a4, a4, -'0'
    li      t6, 9
    bgtu    a4, t6, .Lbad
    lbu     a4, 0(a1)
    bnez    a4, .Lnumber
.Lcreate:
    li      a0, AT_FDCWD
    lla     a1, fifo
    li      a2, fifo_mode
    mv      a3, zero
    li      a7, SYS_MKNODAT
    ecall
    bnez    a0, .Lbad               # Never unlink a colliding path
    li      s4, 1
    li      a0, AT_FDCWD
    lla     a1, fifo
    li      a2, fifo_flags
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lunlink
    mv      s2, a0
    lla     a1, pollfd
    sw      s2, 0(a1)
    li      a0, SIGCHLD
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lclose
    beqz    a0, .Lchild
    mv      s3, a0
    li      a0, 3
    sd      a0, 64(sp)
    sd      zero, 72(sp)
    lla     a0, pollfd
    li      a1, 1
    addi    a2, sp, 64
    mv      a3, zero
    li      a4, 8
    li      a7, SYS_PPOLL
    ecall
    li      t6, 1
    bne     a0, t6, .Labort
    mv      a0, s2
    lla     a1, buffer
    li      a2, 64
    li      a7, SYS_READ
    ecall
    li      t6, prefix_len+2
    blt     a0, t6, .Labort
    add     s5, a1, a0
    addi    s5, s5, -1
    lbu     a0, 0(s5)
    li      t6, 10
    bne     a0, t6, .Labort
    sb      zero, 0(s5)
    lla     a2, prefix
    li      a3, prefix_len
.Lprefix:
    lbu     a4, 0(a1)
    addi    a1, a1, 1
    lbu     a5, 0(a2)
    addi    a2, a2, 1
    bne     a4, a5, .Labort
    addi    a3, a3, -1
    bne     a3, zero, .Lprefix
.Ldigit:
    lbu     a4, 0(a1)
    addi    a1, a1, 1
    addi    a4, a4, -'0'
    li      t6, 9
    bgtu    a4, t6, .Labort
    bltu    a1, s5, .Ldigit
    li      a0, AT_FDCWD
    lla     a1, buffer
    li      a2, tty_flags
    mv      a3, zero
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Labort
    li      t6, 2
    beq     a0, t6, .Lwrite
    mv      s6, a0
    li      a1, 2
    mv      a2, zero
    li      a7, SYS_DUP3
    ecall
    mv      s5, a0
    mv      a0, s6
    li      a7, SYS_CLOSE
    ecall
    bltz    s5, .Labort
.Lwrite:
    li      a0, 2
    lla     a1, err_text
    lla     a2, err_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Labort
    li      a0, STDOUT
    lla     a1, out_text
    lla     a2, out_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Labort
    mv      s4, zero
    j       .Ljoin
.Labort:
    mv      a0, s3                  # Only our unreaped child
    li      a1, 9
    li      a7, SYS_KILL
    ecall
.Ljoin:
    mv      a0, s3
    call    wait_child
    bne     a0, s3, .Lfailed
    beqz    a1, .Lclose
.Lfailed:
    li      s4, 1
.Lclose:
    mv      a0, s2
    li      a7, SYS_CLOSE
    ecall
.Lunlink:
    li      a0, AT_FDCWD
    lla     a1, fifo
    mv      a2, zero
    li      a7, SYS_UNLINKAT
    ecall
    bnez    a0, .Lbad
    mv      a0, s4
    j       .Lreturn
.Lbad:
    li      a0, 1
.Lreturn:
    ld      s1, 16(sp)
    ld      s2, 24(sp)
    ld      s3, 32(sp)
    ld      s4, 40(sp)
    ld      s5, 48(sp)
    ld      s6, 56(sp)
    ld      s11, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 80
    ret
.Lchild:
    addi    sp, sp, -128            # Thirteen argv slots and three envp slots
    bnez    s1, .Lxterm
    mv      a0, s2
    li      a1, STDOUT
    mv      a2, zero
    li      a7, SYS_DUP3
    ecall
    bltz    a0, .Lchild_error
    lla     a0, tty
    sd      a0, 0(sp)
    sd      zero, 8(sp)
    addi    a2, sp, 8
    j       .Lexec
.Lxterm:
    mv      a1, sp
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
    sd      zero, 0(a1)
    addi    a1, a1, 8
    mv      a2, a1
    lla     a0, path
    sd      s1, 0(a1)
    sd      a0, 8(a1)
    sd      zero, 16(a1)
.Lexec:
    ld      a0, 0(sp)
    mv      a1, sp
    li      a7, SYS_EXECVE
    ecall
.Lchild_error:
    li      a0, 1
    li      a7, SYS_EXIT
    ecall
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
