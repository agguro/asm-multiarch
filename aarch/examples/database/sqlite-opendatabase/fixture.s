// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Inject SQLite open and close failures without file access.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
selector:
    .asciz  "FAULT"
name:
    .asciz  "test.sqlite"
message:
    .asciz  "fixture error"
allocation:
    .asciz  "allocation failed"

    .section .bss
state:
    .skip   1

    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, %function
\name:
    .endm

// x0 names the requested file, x1 points at a writable handle slot.
// Set it to private state except on allocation failure. Return a 32-bit
// SQLite status in w0. All doubles use only AAPCS64 volatile state.
    entry   sqlite3_open
    stp     x1, x30, [sp, #-16]!
    adr     x1, name
    bl      strcmp
    cbnz    w0, .Linvalid
    adr     x0, selector
    bl      getenv
    ldp     x1, x30, [sp], #16
    ldrb    w0, [x0]
    adr     x2, state
    strb    w0, [x2]
    cmp     w0, #'N'
    b.eq    .Lallocation
    str     x2, [x1]
    cmp     w0, #'O'
    mov     w0, #14                 // SQLITE_CANTOPEN
    csel    w0, w0, wzr, eq
    ret
.Lallocation:
    str     xzr, [x1]
    mov     w0, #7                  // SQLITE_NOMEM
    ret
.Linvalid:
    brk     #0
    .size   sqlite3_open, .-sqlite3_open

    entry   sqlite3_close
    ldrb    w0, [x0]
    cmp     w0, #'B'
    mov     w0, #5                  // SQLITE_BUSY
    csel    w0, w0, wzr, eq
    ret
    .size   sqlite3_close, .-sqlite3_close

    entry   sqlite3_extended_errcode
    ldrb    w0, [x0]
    cmp     w0, #'B'
    mov     w1, #526                // SQLITE_CANTOPEN_ISDIR
    mov     w0, #5
    csel    w0, w0, w1, eq
    ret
    .size   sqlite3_extended_errcode, .-sqlite3_extended_errcode

    entry   sqlite3_errmsg
    adr     x0, message
    ret
    .size   sqlite3_errmsg, .-sqlite3_errmsg

    entry   sqlite3_errstr
    cmp     w0, #7
    b.ne    .Linvalid
    adr     x0, allocation
    ret
    .size   sqlite3_errstr, .-sqlite3_errstr

// Trace deferred close with the stored selector on stderr.
    entry   sqlite3_close_v2
    adr     x1, state
    ldrb    w2, [x1]
    cmp     w2, #'N'
    csel    x3, xzr, x1, eq
    cmp     x0, x3
    b.ne    .Linvalid
    mov     x0, #2
    mov     x2, #1
    mov     x8, #64                 // Linux write
    svc     #0
    mov     w0, wzr
    ret
    .size   sqlite3_close_v2, .-sqlite3_close

    .section .note.GNU-stack,"",%progbits
