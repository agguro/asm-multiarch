// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Exchange bounded text messages over a System V queue.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Source http://beej.us/guide/bgipc/output/html/multipage/mq.html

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
    .equ    ready_len, .-ready
key_error:
    .ascii  "something went wrong in function ftok()\n"
    .equ    key_len, .-key_error
queue_error:
    .ascii  "could not acquire a unique key\n"
    .equ    queue_len, .-queue_error
removed:
    .ascii  "Identifier removed\n"
    .equ    removed_len, .-removed
prefix:
    .ascii  "Spock: \""
    .equ    prefix_len, .-prefix
suffix:
    .ascii  "\"\n"
    .equ    suffix_len, .-suffix

    .section .data
    .balign 8
message:
    .quad   1                           // Positive mtype, excluded from msgsz
payload:
    .skip   capacity+1

    .macro  output label, length
    adr     x1, \label
    mov     x2, \length
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lfailed
    .endm

    .section .text
    .p2align 2
// Linux entry. Retain the queue ID in w19 and the payload size in x20.
// Only the sender that exclusively created the queue may remove it.
    .global _start
    .type   _start, %function
_start:
    adr     x0, path
    mov     w1, #'B'
    bl      ipc_key
    tbnz    x0, #63, .Lkey
    .ifdef  sender
    mov     w1, #IPC_CREAT_EXCL+0600
    .else
    mov     w1, #0600
    .endif
    mov     x8, #SYS_MSGGET
    svc     #0
    tbnz    x0, #63, .Lqueue
    mov     w19, w0
    output  ready, #ready_len
    .ifdef  sender
    mov     x20, xzr
.Lread:
    mov     w0, #STDIN
    adr     x1, payload
    add     x1, x1, x20
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lfailed
    cbz     x0, .Leof
    ldrb    w0, [x1]
    cmp     w0, #10
    b.eq    .Lsend
    add     x20, x20, #1
    cmp     x20, #capacity
    b.ls    .Lread                  // One spare byte for LF at capacity
    b       .Lfailed
.Lsend:
    mov     w0, w19
    adr     x1, message
    mov     x2, x20
    mov     x3, xzr
    mov     x8, #SYS_MSGSND
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lsend
    cbnz    x0, .Lfailed
    mov     x20, xzr
    b       .Lread
.Leof:
    cbnz    x20, .Lsend
    b       .Lremove
.Lfailed:
    mov     w20, #1
.Lremove:
    mov     w0, w19
    mov     w1, #IPC_RMID
    mov     x2, xzr
    mov     x8, #SYS_MSGCTL
    svc     #0
    cbnz    x0, .Lbad
    mov     w0, w20
    b       .Lexit
    .else
.Lreceive:
    mov     w0, w19
    adr     x1, message
    mov     x2, #capacity
    mov     x3, xzr                 // First available message of any type
    mov     x4, xzr
    mov     x8, #SYS_MSGRCV
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lreceive
    cmn     x0, #EIDRM
    b.eq    .Lremoved
    cmn     x0, #EINVAL             // Removed between successive receives
    b.eq    .Lremoved
    tbnz    x0, #63, .Lfailed
    mov     x20, x0
    output  prefix, #prefix_len
    output  payload, x20
    output  suffix, #suffix_len
    b       .Lreceive
.Lremoved:
    mov     w0, #2
    adr     x1, removed
    mov     x2, #removed_len
    bl      write_span
    tbnz    x0, #63, .Lbad
    mov     w0, wzr
    b       .Lexit
.Lfailed:
    b       .Lbad
    .endif
.Lkey:
    adr     x1, key_error
    mov     x2, #key_len
    b       .Lreport
.Lqueue:
    adr     x1, queue_error
    mov     x2, #queue_len
.Lreport:
    mov     w0, #2
    bl      write_span
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
