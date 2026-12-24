// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Acquire a blocking read or write lock on a local fixture.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Source http://beej.us/guide/bgipc/output/html/multipage/flocking.html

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
    .equ    open_flags, 0x8002         // O_NOFOLLOW | O_RDWR

    .section .rodata
filename:
    .ifdef  subtree
    .asciz  "lockdemo.c"
    .else
    .asciz  "lockdemo.lock"
    .endif
prompt:
    .ascii  "Press <RETURN> to try to get lock: "
    .equ    prompt_len, .-prompt
trying:
    .ascii  "Trying to get lock..."
    .equ    trying_len, .-trying
acquired:
    .ascii  "got lock\nPress <RETURN> to release lock: "
    .equ    acquired_len, .-acquired
unlocked:
    .ascii  "unlocked\n"
    .equ    unlocked_len, .-unlocked
open_error:
    .ascii  "::open error\n"
    .equ    open_len, .-open_error
lock_error:
    .ascii  "::fcntl error\n"
    .equ    lock_len, .-lock_error

    .section .data
    .balign 8
record:
    .short  F_WRLCK, 0                  // l_type, l_whence = SEEK_SET
    .long   0                           // Align off_t
    .quad   0, 0                        // From byte zero through future EOF
    .long   0, 0                        // l_pid ignored for SETLK, trailing padding
key:
    .byte   0

    .macro  display label
    mov     w0, #STDOUT
    adr     x1, \label
    mov     x2, #\label\()_len
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endm
    .macro  enter
    mov     w0, #STDIN
    adr     x1, key
    mov     x2, #1
    bl      read_exact
    cbnz    x0, .Lbad
    .endm

    .section .text
    .p2align 2
// Linux entry. Any argument selects a shared lock. Keep the existing
// descriptor in w19 and the aligned LP64 flock address in x20.
    .global _start
    .type   _start, %function
_start:
    adr     x20, record
    ldr     x0, [sp]
    cmp     x0, #1
    b.ls    .Lopen
    mov     w0, #F_RDLCK
    strh    w0, [x20]
.Lopen:
    mov     x0, #AT_FDCWD
    adr     x1, filename
    mov     x2, #open_flags
    mov     x3, xzr
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lopen_error
    mov     w19, w0
    display prompt
    enter
    display trying
    mov     w1, #F_SETLKW
    bl      change_lock
    tbnz    x0, #63, .Llock_error
    display acquired
    enter
    mov     w0, #F_UNLCK
    strh    w0, [x20]
    mov     w1, #F_SETLK
    bl      change_lock
    tbnz    x0, #63, .Llock_error
    mov     w0, w19
    mov     x8, #SYS_CLOSE
    svc     #0
    tbnz    x0, #63, .Lbad
    display unlocked
    mov     w0, wzr
    b       .Lexit
.Lopen_error:
    adr     x1, open_error
    mov     x2, #open_len
    b       .Lreport
.Llock_error:
    adr     x1, lock_error
    mov     x2, #lock_len
.Lreport:
    mov     w0, #2
    bl      write_span
.Lbad:
    mov     w0, #1                  // Exit releases any outstanding lock
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Private leaf. Apply command w1 to w19 using the record at x20.
// Return zero or negative errno in x0. Clobber x0, x2, x8 and flags.
    .type   change_lock, %function
change_lock:
    mov     w0, w19
    mov     x2, x20
    mov     x8, #SYS_FCNTL
    svc     #0
    cmn     x0, #EINTR
    b.eq    change_lock
    ret
    .size   change_lock, .-change_lock

    .section .note.GNU-stack,"",%progbits
