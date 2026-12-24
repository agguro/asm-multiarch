# =============================================================================
# Project:      asm-linux-maintenance
# File:         pipeline.inc
# Description:  Connect ls to wc -l with a supervised anonymous pipe.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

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
exec_error_end:
pipe_error:
    .ascii  "pipe error\n"
pipe_error_end:
fork_error:
    .ascii  "fork error\n"
fork_error_end:

    .section .text
    .p2align 2
# Linux entry. Supervise two children and return 1 if either fails.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    fork_pipe
    li      a0, SIGCHLD
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lsecond_error
    beqz    a0, .Lcount
    mv      s2, a0
    close_end reader
    close_end writer
    mv      a0, s1
    call    wait_child
    srli    s3, a0, 63
    or      s3, s3, a1
    mv      a0, s2
    call    wait_child
    bltz    a0, .Lbad
    bnez    a1, .Lbad
    bnez    s3, .Lbad
    j       .Lok
.Lsecond_error:
    close_end reader
    close_end writer
    mv      a0, s1
    call    wait_child
    j       .Lfork_error
.Lchild:
    close_end reader
    lw      s1, writer
    li      a1, STDOUT
    lla     s2, list
    addi    sp, sp, -16
    sd      s2, 0(sp)
    sd      zero, 8(sp)
    addi    s3, sp, 8               # Empty envp shares the argv terminator
    j       .Lredirect
.Lcount:
    close_end writer
    lw      s1, reader
    li      a1, STDIN
    lla     s2, count
    lla     a2, lines
    addi    sp, sp, -32
    sd      s2, 0(sp)
    sd      a2, 8(sp)
    sd      zero, 16(sp)
    addi    s3, sp, 16
.Lredirect:
    beq     s1, a1, .Lexec
    mv      a0, s1
    mv      a2, zero
    li      a7, SYS_DUP3
    ecall
    bltz    a0, .Lexec_error
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
.Lexec:
    mv      a0, s2
    mv      a1, sp
    mv      a2, s3
    li      a7, SYS_EXECVE
    ecall
.Lexec_error:
    li      a0, 2
    send    exec_error
    j       .Lbad
