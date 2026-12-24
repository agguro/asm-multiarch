# =============================================================================
# Project:      asm-linux-maintenance
# File:         rows.inc
# Description:  Stream a single text column from an unbuffered result.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
.Lnewline:
    .byte   10
.Lnull_text:
    .asciz  "NULL"

    .macro  resolve_operation
    resolve mysql_query
    resolve mysql_errno
    resolve mysql_use_result
    resolve mysql_fetch_row
    resolve mysql_free_result
    .endm

# Input s1 is the open connection. Keep result in s3, field in s4
# and error in s5 across LP64D calls. On success fall through to flush.
# On failure diagnose before releasing the associated result or connection.
    .macro  perform_operation
    mv      a0, s1
    lla     a1, query
    client_call mysql_query
    mv      s5, a0
    mv      a0, s1
    client_call mysql_errno
    or      a0, a0, s5
    bnez    a0, .Lclient_failed
    mv      a0, s1
    client_call mysql_use_result
    beqz    a0, .Lclient_failed
    mv      s3, a0
.Lnext_row:
    mv      a0, s3
    client_call mysql_fetch_row
    beqz    a0, .Lno_row

# The client owns the field until the next fetch. Keep it read-only and
# emit the newline separately. SQL NULL is distinct from an empty string.
    ld      s4, 0(a0)
    bnez    s4, .Ltext
    lla     s4, .Lnull_text
.Ltext:
    mv      a0, s4
    call    strlen
    mv      a2, a0
    mv      a1, s4
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lwrite_error
    li      a0, STDOUT
    lla     a1, .Lnewline
    li      a2, 1
    call    write_span
    bgez    a0, .Lnext_row
.Lwrite_error:
    li      s5, 1
    j       .Lfree
.Lno_row:
    mv      a0, s1
    client_call mysql_errno
    mv      s5, a0
    beqz    a0, .Lfree
    mv      a0, s1
    client_call mysql_error
    mv      a2, a0
    lla     a1, .Lerror
    li      a0, 2
    call    dprintf
.Lfree:
    mv      a0, s3
    client_call mysql_free_result
    bnez    s5, .Lfailed
    .endm
    .include "../session.inc"
