# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Exchange bounded text messages over a System V queue.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/mq.html

    .include "linux.inc"
    .equ    SYS_MSGGET, 186
    .equ    SYS_MSGCTL, 187
    .equ    SYS_MSGRCV, 188
    .equ    SYS_MSGSND, 189
    .equ    IPC_RMID, 0
    .equ    IPC_CREAT_EXCL, 03000
    .equ    EIDRM, 43
    .equ    EINVAL, 22
    .equ    capacity, 200

    .section .rodata
path:
    .asciz  "./kirk"
ready:
    .ifdef  sender
    .ascii  "Enter lines of text (max. 200 characters), ^D to quit:\n"
    .else
    .ascii  "Spock: Ready to receive messages, captain.\n"
    .endif
ready_end:
key_error:
    .ascii  "something went wrong in function ftok()\n"
key_error_end:
queue_error:
    .ascii  "could not acquire a unique key\n"
queue_error_end:
removed:
    .ascii  "Identifier removed\n"
removed_end:
prefix:
    .ascii  "Spock: \""
prefix_end:
suffix:
    .ascii  "\"\n"
suffix_end:

    .section .data
    .balign 8
message:
    .quad   1                       # Positive mtype, excluded from msgsz
payload:
    .skip   capacity+1

    .macro  output label, length
    lla     a1, \label
    .ifb    \length
    lla     a2, \label\()_end
    sub     a2, a2, a1
    .else
    mv      a2, \length
    .endif
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lfailed
    .endm

    .section .text
    .p2align 2
# Linux entry. Retain the queue ID in s1 and the payload size in s2.
# Only the sender that exclusively created the queue may remove it.
    .global _start
    .type   _start, @function
_start:
    lla     a0, path
    li      a1, 'B'
    call    ipc_key
    bltz    a0, .Lkey
    .ifdef  sender
    li      a1, IPC_CREAT_EXCL+0600
    .else
    li      a1, 0600
    .endif
    li      a7, SYS_MSGGET
    ecall
    bltz    a0, .Lqueue
    mv      s1, a0
    output  ready
    .ifdef  sender
    mv      s2, zero
.Lread:
    li      a0, STDIN
    lla     a1, payload
    add     a1, a1, s2
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lfailed
    beqz    a0, .Leof
    lbu     a0, 0(a1)
    li      t6, 10
    beq     a0, t6, .Lsend
    addi    s2, s2, 1
    li      t6, capacity
    bleu    s2, t6, .Lread          # One spare byte for LF at capacity
    j       .Lfailed
.Lsend:
    mv      a0, s1
    lla     a1, message
    mv      a2, s2
    mv      a3, zero
    li      a7, SYS_MSGSND
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lsend
    bnez    a0, .Lfailed
    mv      s2, zero
    j       .Lread
.Leof:
    bnez    s2, .Lsend
    j       .Lremove
.Lfailed:
    li      s2, 1
.Lremove:
    mv      a0, s1
    li      a1, IPC_RMID
    mv      a2, zero
    li      a7, SYS_MSGCTL
    ecall
    bnez    a0, .Lbad
    mv      a0, s2
    j       .Lexit
    .else
.Lreceive:
    mv      a0, s1
    lla     a1, message
    li      a2, capacity
    mv      a3, zero                # First available message of any type
    mv      a4, zero
    li      a7, SYS_MSGRCV
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lreceive
    li      t6, -EIDRM
    beq     a0, t6, .Lremoved
    li      t6, -EINVAL
    beq     a0, t6, .Lremoved
    bltz    a0, .Lfailed
    mv      s2, a0
    output  prefix
    output  payload, s2
    output  suffix
    j       .Lreceive
.Lremoved:
    li      a0, 2
    lla     a1, removed
    lla     a2, removed_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
    mv      a0, zero
    j       .Lexit
.Lfailed:
    j       .Lbad
    .endif
.Lkey:
    lla     a1, key_error
    lla     a2, key_error_end
    sub     a2, a2, a1
    j       .Lreport
.Lqueue:
    lla     a1, queue_error
    lla     a2, queue_error_end
    sub     a2, a2, a1
.Lreport:
    li      a0, 2
    call    write_span
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
