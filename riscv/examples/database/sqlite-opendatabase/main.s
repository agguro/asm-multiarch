# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Open or create a SQLite database and report extended errors.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .bss
    .balign 8
handle:
    .skip   8

    .section .rodata
filename:
    .asciz  "test.sqlite"
opened:
    .asciz  "The database 'test.sqlite' is successfully opened"
failed:
    .asciz  "The database 'test.sqlite' could not be created"
diagnostic:
    .asciz  "The error returned is: %d - %s.\n"
references:
    .ascii  "More info can be found at: http://www.sqlite.org/c3ref/open.html and "
    .asciz  "http://www.sqlite.org/c3ref/close.html"

    .section .text
    .p2align 2
# Linux entry, no arguments. s1 owns the database handle and s2 holds
# the SQLite code until converted to an exit status (0 success, 1 failure).
    .global _start
    .type   _start, @function
_start:
    lla     a0, filename
    lla     a1, handle
    call    sqlite3_open
    mv      s2, a0
    lla     s1, handle
    ld      s1, 0(s1)
    bnez    s2, .Lopen_error
    lla     a0, opened
    call    puts
    sltz    s2, a0
    mv      a0, s1
    call    sqlite3_close
    beqz    a0, .Lfinish
    mv      s2, a0                  # A busy handle remains valid.
    j       .Ldiagnose
.Lopen_error:
    lla     a0, failed
    call    puts
.Ldiagnose:
    beqz    s1, .Lno_handle
    mv      a0, s1
    call    sqlite3_extended_errcode
    mv      s2, a0
    mv      a0, s1
    call    sqlite3_errmsg
    j       .Lprint
.Lno_handle:
    mv      a0, s2
    call    sqlite3_errstr
.Lprint:
    mv      a2, a0
    mv      a1, s2
    lla     a0, diagnostic
    call    printf                  # Message lifetime ends at close.
    mv      a0, s1
    call    sqlite3_close_v2
    li      s2, 1
.Lfinish:
    lla     a0, references
    call    puts
    bltz    a0, .Lbad
    mv      a0, zero
    call    fflush
    beqz    a0, .Lexit
.Lbad:
    li      s2, 1
.Lexit:
    mv      a0, s2
    call    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
