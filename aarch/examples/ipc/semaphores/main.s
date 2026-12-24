// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Initialize, acquire and remove one local System V semaphore.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// The historical initsem sketch credits W. Richard Stevens, UNIX Network
// Programming, second edition, volume 2, lockvsem.c, page 295.

    .include "linux.inc"
    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_IOCTL, 29
    .equ    AT_FDCWD, -100
    .equ    TCGETS, 0x5401
    .equ    TCSETS, 0x5402
    .equ    ENOTTY, 25
    .equ    local_flags, 12
    .equ    termios_size, 36
    .equ    SYS_SEMGET, 190
    .equ    SYS_SEMOP, 193
    .equ    SYS_SEMCTL, 191
    .equ    SYS_UNLINKAT, 35
    .equ    SYS_NANOSLEEP, 101
    .equ    IPC_STAT, 2
    .equ    IPC_RMID, 0
    .equ    create_exclusive, 03600
    .equ    SEM_UNDO, 0x1000
    .equ    sem_otime, 48
    .equ    EEXIST, 17
    .equ    nofollow, 0x8000
    .equ    new_file, nofollow+0301     // O_WRONLY | O_CREAT | O_EXCL

    .section .rodata
path:
    .asciz  "./semdemo"
receipt:
    .asciz  ".semdemo.id"
key_error:
    .ascii  "cannot get IPC key from ftok function\n"
    .equ    key_len, .-key_error
get_error:
    .ascii  "cannot get semaphore.\n"
    .equ    get_len, .-get_error
ctl_error:
    .ascii  "ERROR SEMCTL\n"
    .equ    ctl_len, .-ctl_error
    .ifdef  demo
init_error:
    .ascii  "semaphore could not be initialized\n"
    .equ    init_len, .-init_error
op_error:
    .ascii  "sem operation error\n"
    .equ    op_len, .-op_error
prompt:
    .ascii  "Press return to lock: \n"
    .equ    prompt_len, .-prompt
trying:
    .ascii  "Trying to lock...\n"
    .equ    trying_len, .-trying
locked:
    .ascii  "Locked.\nPress return to unlock: \n"
    .equ    locked_len, .-locked
unlocked:
    .ascii  "Unlocked.\n"
    .equ    unlocked_len, .-unlocked
    .balign 8
delay:
    .quad   1, 0
signals:
    .byte   1, 2, 3, 13, 15, 20, 0
    .balign 2
initial:
    .short  0, 1, 0                     // Publish readiness without an undo entry
acquire:
    .short  0, -1, SEM_UNDO
release:
    .short  0, 1, SEM_UNDO
    .endif

    .section .bss
    .balign 8
info:
    .skip   104
saved:
    .skip   termios_size
temporary:
    .skip   termios_size
identifier:
    .skip   4
key:
    .skip   1
active:
    .skip   1

    .macro  output label
    mov     w0, #STDOUT
    adr     x1, \label
    mov     x2, #\label\()_len
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endm
    .macro  diagnostic label, length
    adr     x1, \label
    mov     x2, #\length
    b       .Lreport
    .endm

    .section .text
    .p2align 2
// Linux entry. Retain the set ID in w19 and the lookup key in w20.
// Only the exclusive creator initializes the set and writes a receipt.
    .global _start
    .type   _start, %function
_start:
    adr     x0, path
    mov     w1, #'J'
    bl      ipc_key
    tbnz    x0, #63, .Lkey
    mov     w20, w0
    .ifdef  demo
    mov     w1, #1
    mov     w2, #create_exclusive
    mov     x8, #SYS_SEMGET
    svc     #0
    cmn     x0, #EEXIST
    b.eq    .Lexisting
    tbnz    x0, #63, .Lget
    mov     w19, w0
    adr     x1, identifier
    str     w19, [x1]
    mov     x0, #AT_FDCWD
    adr     x1, receipt
    mov     w2, #new_file
    mov     w3, #0600
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lrollback
    mov     w21, w0
    adr     x1, identifier
    mov     x2, #4
    bl      write_span
    mov     x22, x0
    mov     w0, w21
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    x0, .Ldiscard
    cmp     x22, #4
    b.ne    .Ldiscard
    adr     x1, initial
    bl      operate
    cbnz    x0, .Ldiscard
    b       .Lready
.Ldiscard:
    bl      unlink_receipt
.Lrollback:
    bl      remove_set
    b       .Linit
.Lexisting:
    .endif
    mov     w0, w20
    mov     w1, #1
    mov     w2, wzr
    mov     x8, #SYS_SEMGET
    svc     #0
    tbnz    x0, #63, .Lget
    mov     w19, w0
    .ifdef  demo
    mov     w21, #10
.Lpoll:
    mov     w0, w19
    mov     w1, wzr
    mov     w2, #IPC_STAT
    adr     x3, info
    mov     x8, #SYS_SEMCTL
    svc     #0
    cbnz    x0, .Lctl
    ldr     x0, info+sem_otime
    cbnz    x0, .Lvalidate
    subs    w21, w21, #1
    b.eq    .Linit
    adr     x0, delay
    mov     x1, xzr
    mov     x8, #SYS_NANOSLEEP
    svc     #0
    b       .Lpoll
.Lvalidate:
    .endif
    // Reject key collisions before joining or removing the set.
    mov     x0, #AT_FDCWD
    adr     x1, receipt
    mov     w2, #nofollow+0x800     // Nonblocking if the path is a FIFO
    mov     x3, xzr
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lget
    mov     w21, w0
    adr     x1, identifier
    mov     x2, #4
    bl      read_exact
    mov     x22, x0
    mov     w0, w21
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    x22, .Lget
    ldr     w0, identifier
    cmp     w0, w19
    b.ne    .Lget
    .ifdef  demo
.Lready:
    adr     x21, signals
.Linstall:
    ldrb    w0, [x21], #1
    cbz     w0, .Lprompt
    adr     x1, interrupted
    mov     x2, xzr
    bl      install_signal
    cbnz    x0, .Lbad
    b       .Linstall
.Lprompt:
    output  prompt
    bl      enter
    output  trying
    adr     x1, acquire
    bl      operate
    cbnz    x0, .Lop
    output  locked
    bl      enter
    adr     x1, release
    bl      operate
    cbnz    x0, .Lop
    output  unlocked
    .else
    bl      remove_set
    cbnz    x0, .Lctl
    bl      unlink_receipt
    cbnz    x0, .Lctl
    .endif
    mov     w0, wzr
    b       .Lexit
    .ifdef  demo
.Lop:
    diagnostic op_error, op_len
.Linit:
    diagnostic init_error, init_len
    .endif
.Lkey:
    diagnostic key_error, key_len
.Lget:
    diagnostic get_error, get_len
.Lctl:
    diagnostic ctl_error, ctl_len
.Lreport:
    mov     w0, #2
    bl      write_span
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Remove only a newly created or receipt-verified ID in w19.
// Return zero or negative errno in x0. Clobber x0-x3 and x8.
    .type   remove_set, %function
remove_set:
    mov     w0, w19
    mov     w1, wzr
    mov     w2, #IPC_RMID
    mov     x3, xzr
    mov     x8, #SYS_SEMCTL
    svc     #0
    ret
    .size   remove_set, .-remove_set

// Delete the local receipt after rollback or successful removal.
// Return zero or negative errno in x0. Clobber x0-x2 and x8.
    .type   unlink_receipt, %function
unlink_receipt:
    mov     x0, #AT_FDCWD
    adr     x1, receipt
    mov     x2, xzr
    mov     x8, #SYS_UNLINKAT
    svc     #0
    ret
    .size   unlink_receipt, .-unlink_receipt

    .ifdef  demo
// Apply one six-byte operation at x1 to w19. Return zero or negative
// errno in x0. Clobber x0, x2, x8 and flags.
    .type   operate, %function
operate:
    mov     w0, w19
    mov     x2, #1
    mov     x8, #SYS_SEMOP
    svc     #0
    cmn     x0, #EINTR
    b.eq    operate
    ret
    .size   operate, .-operate

// Read stdin through LF without echo on a terminal. Preserve the link
// register across read_exact. EOF and error exit after restoration.
// SEM_UNDO releases a held lock. Clobber volatile registers and flags.
    .type   enter, %function
enter:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     w0, #STDIN
    mov     w1, #TCGETS
    adr     x2, saved
    mov     x8, #SYS_IOCTL
    svc     #0
    cmn     x0, #ENOTTY
    b.eq    .Lread
    cbnz    x0, .Lbad
    adr     x3, temporary
    mov     w4, #termios_size
.Lcopy:
    ldrb    w5, [x2], #1
    strb    w5, [x3], #1
    subs    w4, w4, #1
    b.ne    .Lcopy
    adr     x2, temporary
    ldr     w3, [x2, #local_flags]
    mov     w4, #2|8|64             // ICANON, ECHO and ECHONL
    bic     w3, w3, w4
    str     w3, [x2, #local_flags]
    strb    wzr, [x2, #22]          // VTIME
    mov     w3, #1
    strb    w3, [x2, #23]           // VMIN
    adr     x4, active
    strb    w3, [x4]
    mov     w0, #STDIN
    mov     w1, #TCSETS
    mov     x8, #SYS_IOCTL
    svc     #0
    cbnz    x0, interrupted
.Lread:
    mov     w0, #STDIN
    adr     x1, key
    mov     x2, #1
    bl      read_exact
    cbnz    x0, interrupted
    ldrb    w0, [x1, #-1]
    cmp     w0, #10
    b.ne    .Lread
    mov     w9, wzr
    b       .Lrestore
    .size   enter, .-enter

// Termination signal or input failure. Restore the terminal if active
// and exit 1. Only a normal LF returns to the caller of enter.
    .type   interrupted, %function
interrupted:
    mov     w9, #1
.Lrestore:
    adr     x4, active
    ldrb    w0, [x4]
    cbz     w0, .Lcheck
    mov     w0, #STDIN
    mov     w1, #TCSETS
    adr     x2, saved
    mov     x8, #SYS_IOCTL
    svc     #0
    cbnz    x0, .Lbad
    strb    wzr, [x4]
.Lcheck:
    cbnz    w9, .Lbad
    ldp     x29, x30, [sp], #16
    ret
    .size   interrupted, .-interrupted
    .endif

    .section .note.GNU-stack,"",%progbits
