# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Initialize, acquire and remove one local System V semaphore.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# The historical initsem sketch credits W. Richard Stevens, UNIX Network
# Programming, second edition, volume 2, lockvsem.c, page 295.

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
    .equ    nofollow, 0x20000
    .equ    new_file, nofollow+0301 # O_WRONLY | O_CREAT | O_EXCL

    .section .rodata
path:
    .asciz  "./semdemo"
receipt:
    .asciz  ".semdemo.id"
key_error:
    .ascii  "cannot get IPC key from ftok function\n"
key_error_end:
get_error:
    .ascii  "cannot get semaphore.\n"
get_error_end:
ctl_error:
    .ascii  "ERROR SEMCTL\n"
ctl_error_end:
    .ifdef  demo
init_error:
    .ascii  "semaphore could not be initialized\n"
init_error_end:
op_error:
    .ascii  "sem operation error\n"
op_error_end:
prompt:
    .ascii  "Press return to lock: \n"
prompt_end:
trying:
    .ascii  "Trying to lock...\n"
trying_end:
locked:
    .ascii  "Locked.\nPress return to unlock: \n"
locked_end:
unlocked:
    .ascii  "Unlocked.\n"
unlocked_end:
    .balign 8
delay:
    .quad   1, 0
signals:
    .byte   1, 2, 3, 13, 15, 20, 0
    .balign 2
initial:
    .short  0, 1, 0                 # Publish readiness without an undo entry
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
    li      a0, STDOUT
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
    .endm
    .macro  diagnostic label
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    j       .Lreport
    .endm

    .section .text
    .p2align 2
# Linux entry. Retain the set ID in s1 and the lookup key in s2.
# Only the exclusive creator initializes the set and writes a receipt.
    .global _start
    .type   _start, @function
_start:
    lla     a0, path
    li      a1, 'J'
    call    ipc_key
    bltz    a0, .Lkey
    mv      s2, a0
    .ifdef  demo
    li      a1, 1
    li      a2, create_exclusive
    li      a7, SYS_SEMGET
    ecall
    li      t6, -EEXIST
    beq     a0, t6, .Lexisting
    bltz    a0, .Lget
    mv      s1, a0
    lla     a1, identifier
    sw      s1, 0(a1)
    li      a0, AT_FDCWD
    lla     a1, receipt
    li      a2, new_file
    li      a3, 0600
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lrollback
    mv      s3, a0
    lla     a1, identifier
    li      a2, 4
    call    write_span
    mv      s4, a0
    mv      a0, s3
    li      a7, SYS_CLOSE
    ecall
    bnez    a0, .Ldiscard
    li      t6, 4
    bne     s4, t6, .Ldiscard
    lla     a1, initial
    call    operate
    bnez    a0, .Ldiscard
    j       .Lready
.Ldiscard:
    call    unlink_receipt
.Lrollback:
    call    remove_set
    j       .Linit
.Lexisting:
    .endif
    mv      a0, s2
    li      a1, 1
    mv      a2, zero
    li      a7, SYS_SEMGET
    ecall
    bltz    a0, .Lget
    mv      s1, a0
    .ifdef  demo
    li      s3, 10
.Lpoll:
    mv      a0, s1
    mv      a1, zero
    li      a2, IPC_STAT
    lla     a3, info
    li      a7, SYS_SEMCTL
    ecall
    bnez    a0, .Lctl
    lla     a0, info
    ld      a0, sem_otime(a0)
    bnez    a0, .Lvalidate
    addi    s3, s3, -1
    beq     s3, zero, .Linit
    lla     a0, delay
    mv      a1, zero
    li      a7, SYS_NANOSLEEP
    ecall
    j       .Lpoll
.Lvalidate:
    .endif
# Reject key collisions before joining or removing the set.
    li      a0, AT_FDCWD
    lla     a1, receipt
    li      a2, nofollow+0x800      # Nonblocking if the path is a FIFO
    mv      a3, zero
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lget
    mv      s3, a0
    lla     a1, identifier
    li      a2, 4
    call    read_exact
    mv      s4, a0
    mv      a0, s3
    li      a7, SYS_CLOSE
    ecall
    bnez    s4, .Lget
    lla     a0, identifier
    lw      a0, 0(a0)
    bne     a0, s1, .Lget
    .ifdef  demo
.Lready:
    lla     s3, signals
.Linstall:
    lbu     a0, 0(s3)
    addi    s3, s3, 1
    beqz    a0, .Lprompt
    lla     a1, interrupted
    mv      a2, zero
    call    install_signal
    bnez    a0, .Lbad
    j       .Linstall
.Lprompt:
    output  prompt
    call    enter
    output  trying
    lla     a1, acquire
    call    operate
    bnez    a0, .Lop
    output  locked
    call    enter
    lla     a1, release
    call    operate
    bnez    a0, .Lop
    output  unlocked
    .else
    call    remove_set
    bnez    a0, .Lctl
    call    unlink_receipt
    bnez    a0, .Lctl
    .endif
    mv      a0, zero
    j       .Lexit
    .ifdef  demo
.Lop:
    diagnostic op_error
.Linit:
    diagnostic init_error
    .endif
.Lkey:
    diagnostic key_error
.Lget:
    diagnostic get_error
.Lctl:
    diagnostic ctl_error
.Lreport:
    li      a0, 2
    call    write_span
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Remove only a newly created or receipt-verified ID in s1.
# Return zero or negative errno in a0. Clobber a0-a3 and a7.
    .type   remove_set, @function
remove_set:
    mv      a0, s1
    mv      a1, zero
    li      a2, IPC_RMID
    mv      a3, zero
    li      a7, SYS_SEMCTL
    ecall
    ret
    .size   remove_set, .-remove_set

# Delete the local receipt after rollback or successful removal.
# Return zero or negative errno in a0. Clobber a0-a2 and a7.
    .type   unlink_receipt, @function
unlink_receipt:
    li      a0, AT_FDCWD
    lla     a1, receipt
    mv      a2, zero
    li      a7, SYS_UNLINKAT
    ecall
    ret
    .size   unlink_receipt, .-unlink_receipt

    .ifdef  demo
# Apply one six-byte operation at a1 to s1. Return zero or negative
# errno in a0. Clobber a0, a2, a7 and t6.
    .type   operate, @function
operate:
    mv      a0, s1
    li      a2, 1
    li      a7, SYS_SEMOP
    ecall
    li      t6, -EINTR
    beq     a0, t6, operate
    ret
    .size   operate, .-operate

# Read stdin through LF without echo on a terminal. Preserve the link
# register across read_exact. EOF and error exit after restoration.
# SEM_UNDO releases a held lock. Clobber volatile registers.
    .type   enter, @function
enter:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    li      a0, STDIN
    li      a1, TCGETS
    lla     a2, saved
    li      a7, SYS_IOCTL
    ecall
    li      t6, -ENOTTY
    beq     a0, t6, .Lread
    bnez    a0, .Lbad
    lla     a3, temporary
    li      a4, termios_size
.Lcopy:
    lbu     a5, 0(a2)
    addi    a2, a2, 1
    sb      a5, 0(a3)
    addi    a3, a3, 1
    addi    a4, a4, -1
    bne     a4, zero, .Lcopy
    lla     a2, temporary
    lw      a3, local_flags(a2)
    li      a4, 2|8|64              # ICANON, ECHO and ECHONL
    not     a4, a4
    and     a3, a3, a4
    sw      a3, local_flags(a2)
    sb      zero, 22(a2)            # VTIME
    li      a3, 1
    sb      a3, 23(a2)              # VMIN
    lla     a4, active
    sb      a3, 0(a4)
    li      a0, STDIN
    li      a1, TCSETS
    li      a7, SYS_IOCTL
    ecall
    bnez    a0, interrupted
.Lread:
    li      a0, STDIN
    lla     a1, key
    li      a2, 1
    call    read_exact
    bnez    a0, interrupted
    lbu     a0, -1(a1)
    li      t6, 10
    bne     a0, t6, .Lread
    mv      t0, zero
    j       .Lrestore
    .size   enter, .-enter

# Termination signal or input failure. Restore the terminal if active
# and exit 1. Only a normal LF returns to the caller of enter.
    .type   interrupted, @function
interrupted:
    li      t0, 1
.Lrestore:
    lla     a4, active
    lbu     a0, 0(a4)
    beqz    a0, .Lcheck
    li      a0, STDIN
    li      a1, TCSETS
    lla     a2, saved
    li      a7, SYS_IOCTL
    ecall
    bnez    a0, .Lbad
    sb      zero, 0(a4)
.Lcheck:
    bnez    t0, .Lbad
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   interrupted, .-interrupted
    .endif

    .section .note.GNU-stack,"",@progbits
