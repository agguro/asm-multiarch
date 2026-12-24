# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report both process IDs and an interactive child exit status.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/fork.html

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
    .equ    SYS_GETPID, 172
    .equ    SYS_GETPPID, 173

    .section .data
parent:
    .ascii  "PARENT: This is the parent process!\nPARENT: My PID is "
parent_end:
    .skip   21
offspring:
    .ascii  "PARENT: My child's PID is "
offspring_end:
    .skip   21
waiting:
    .ascii  "PARENT: I'm now waiting for my child to exit()...\n"
waiting_end:
status:
    .ascii  "PARENT: My child's exit status is: "
status_end:
    .skip   21
farewell:
    .ascii  "PARENT: I'm outta here!\n"
farewell_end:
child:
    .ascii  " CHILD: This is the child process!\n CHILD: My PID is "
child_end:
    .skip   21
ancestor:
    .ascii  " CHILD: My parent's PID is "
ancestor_end:
    .skip   21
prompt:
    .ascii  " CHILD: Enter my exit status (make it small 0-255): "
prompt_end:
bye:
    .ascii  " CHILD: I'm outta here!\n"
bye_end:
fork_error:
    .ascii  "Fork error\n"
fork_error_end:
wait_error:
    .ascii  "Wait4 error\n"
wait_error_end:
input:
    .byte   0

    .macro  show label, number=0
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    .if     \number
    call    decimal_line
    .endif
    li      a0, STDOUT
    call    write_span
    bgez    a0, .Lok\@
    li      s2, 1                   # Remember output failure until reaping
.Lok\@:
    .endm

    .section .text
    .p2align 2
# Linux entry without arguments. Keep child PID in s1 in the parent.
# The child uses s1 as an accumulator for the requested exit status.
    .global _start
    .type   _start, @function
_start:
    mv      s2, zero
    li      a0, SIGCHLD
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfork_error
    beqz    a0, .Lchild
    mv      s1, a0
    li      a7, SYS_GETPID
    ecall
    show    parent, 1
    mv      a0, s1
    show    offspring, 1
    show    waiting
    mv      a0, s1
    call    wait_child
    bltz    a0, .Lwait_error
    andi    t5, a1, 127
    bne     t5, zero, .Lwait_error
    srli    a0, a1, 8
    andi    a0, a0, 255
    show    status, 1
    show    farewell
    mv      a0, s2
    j       .Lexit
.Lchild:
    li      a7, SYS_GETPID
    ecall
    show    child, 1
    li      a7, SYS_GETPPID
    ecall
    show    ancestor, 1
    show    prompt
    bnez    s2, .Lbad
    mv      s1, zero
    li      s3, 3
    lla     a1, input
.Lread:
    li      a0, STDIN
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lbad
    beqz    a0, .Ldone
    lbu     a0, 0(a1)
    li      t6, 10
    beq     a0, t6, .Ldone
    beqz    s3, .Lread              # Drain to LF or EOF
    beqz    a0, .Ldrain
    slli    a2, s1, 1
    slli    t0, s1, 3
    add     a2, a2, t0              # Multiply by ten with two shifts
    andi    a0, a0, 15              # Keep the low nibble even for letters
    add     s1, a2, a0
    andi    s1, s1, 255
    addi    s3, s3, -1
    j       .Lread
.Ldrain:
    mv      s3, zero
    j       .Lread
.Ldone:
    show    bye
    mv      a0, s1
    j       .Lexit
.Lfork_error:
    show    fork_error
    j       .Lbad
.Lwait_error:
    show    wait_error
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
