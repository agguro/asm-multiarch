# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Inject SQLite open and close failures without file access.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    .type   \name, @function
\name:
    .endm

# a0 names the requested file, a1 points at a writable handle slot.
# Set it to private state except on allocation failure. Return a 32-bit
# SQLite status in a0. All doubles use only LP64D volatile state.
    entry   sqlite3_open
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    lla     a1, name
    call    strcmp
    bnez    a0, .Linvalid
    lla     a0, selector
    call    getenv
    ld      a1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    beqz    a0, .Linvalid
    lbu     a0, 0(a0)
    lla     a2, state
    sb      a0, 0(a2)
    li      t6, 'N'
    beq     a0, t6, .Lallocation
    sd      a2, 0(a1)
    li      t6, 'O'
    bne     a0, t6, .Lok
    li      a0, 14                  # SQLITE_CANTOPEN
    ret
.Lallocation:
    sd      zero, 0(a1)
    li      a0, 7                   # SQLITE_NOMEM
    ret
.Linvalid:
    ebreak
    .size   sqlite3_open, .-sqlite3_open

    entry   sqlite3_close
    lbu     a0, 0(a0)
    li      t6, 'B'
    bne     a0, t6, .Lok
    li      a0, 5                   # SQLITE_BUSY
    ret
.Lok:
    li      a0, 0
    ret
    .size   sqlite3_close, .-sqlite3_close

    entry   sqlite3_extended_errcode
    lbu     a0, 0(a0)
    li      t6, 'B'
    beq     a0, t6, .Lbusy
    li      a0, 526                 # SQLITE_CANTOPEN_ISDIR
    ret
.Lbusy:
    li      a0, 5
    ret
    .size   sqlite3_extended_errcode, .-sqlite3_extended_errcode

    entry   sqlite3_errmsg
    lla     a0, message
    ret
    .size   sqlite3_errmsg, .-sqlite3_errmsg

    entry   sqlite3_errstr
    li      t6, 7
    bne     a0, t6, .Linvalid
    lla     a0, allocation
    ret
    .size   sqlite3_errstr, .-sqlite3_errstr

# Trace deferred close with the stored selector on stderr.
    entry   sqlite3_close_v2
    lla     a1, state
    lbu     a2, 0(a1)
    li      t6, 'N'
    mv      a3, a1
    bne     a2, t6, .Lcheck
    mv      a3, zero
.Lcheck:
    bne     a0, a3, .Linvalid
    li      a0, 2
    li      a2, 1
    li      a7, 64                  # Linux write
    ecall
    mv      a0, zero
    ret
    .size   sqlite3_close_v2, .-sqlite3_close

    .section .note.GNU-stack,"",@progbits
