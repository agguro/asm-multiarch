# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Acquire a blocking read or write lock on a local fixture.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/flocking.html

    .include "linux.inc"
    .equ    SYS_OPENAT, 56
    .equ    AT_FDCWD, -100
    .equ    SYS_CLOSE, 57
    .equ    SYS_FCNTL, 25
    .equ    F_SETLK, 6
    .equ    F_SETLKW, 7
    .equ    F_RDLCK, 0
    .equ    F_WRLCK, 1
    .equ    F_UNLCK, 2
    .equ    open_flags, 0x20002      # O_NOFOLLOW | O_RDWR

    .section .rodata
filename:
    .ifdef  subtree
    .asciz  "lockdemo.c"
    .else
    .asciz  "lockdemo.lock"
    .endif
prompt:
    .ascii  "Press <RETURN> to try to get lock: "
prompt_end:
trying:
    .ascii  "Trying to get lock..."
trying_end:
acquired:
    .ascii  "got lock\nPress <RETURN> to release lock: "
acquired_end:
unlocked:
    .ascii  "unlocked\n"
unlocked_end:
open_error:
    .ascii  "::open error\n"
open_error_end:
lock_error:
    .ascii  "::fcntl error\n"
lock_error_end:

    .section .data
    .balign 8
record:
    .short  F_WRLCK, 0              # l_type, l_whence = SEEK_SET
    .long   0                       # Align off_t
    .quad   0, 0                    # From byte zero through future EOF
    .long   0, 0                    # l_pid ignored for SETLK, trailing padding
key:
    .byte   0

    .macro  display label
    li      a0, STDOUT
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
    .endm
    .macro  enter
    li      a0, STDIN
    lla     a1, key
    li      a2, 1
    call    read_exact
    bnez    a0, .Lbad
    .endm

    .section .text
    .p2align 2
# Linux entry. Any argument selects a shared lock. Keep the existing
# descriptor in s1 and the aligned LP64 flock address in s2.
    .global _start
    .type   _start, @function
_start:
    lla     s2, record
    ld      a0, 0(sp)
    li      t6, 1
    bleu    a0, t6, .Lopen
    li      a0, F_RDLCK
    sh      a0, 0(s2)
.Lopen:
    li      a0, AT_FDCWD
    lla     a1, filename
    li      a2, open_flags
    mv      a3, zero
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lopen_error
    mv      s1, a0
    display prompt
    enter
    display trying
    li      a1, F_SETLKW
    call    change_lock
    bltz    a0, .Llock_error
    display acquired
    enter
    li      a0, F_UNLCK
    sh      a0, 0(s2)
    li      a1, F_SETLK
    call    change_lock
    bltz    a0, .Llock_error
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    bltz    a0, .Lbad
    display unlocked
    mv      a0, zero
    j       .Lexit
.Lopen_error:
    lla     a1, open_error
    lla     a2, open_error_end
    sub     a2, a2, a1
    j       .Lreport
.Llock_error:
    lla     a1, lock_error
    lla     a2, lock_error_end
    sub     a2, a2, a1
.Lreport:
    li      a0, 2
    call    write_span
.Lbad:
    li      a0, 1                   # Exit releases any outstanding lock
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Private leaf. Apply command a1 to s1 using the record at s2.
# Return zero or negative errno in a0. Clobber a0, a2, a7 and t6.
    .type   change_lock, @function
change_lock:
    mv      a0, s1
    mv      a2, s2
    li      a7, SYS_FCNTL
    ecall
    li      t6, -EINTR
    beq     a0, t6, change_lock
    ret
    .size   change_lock, .-change_lock

    .section .note.GNU-stack,"",@progbits
