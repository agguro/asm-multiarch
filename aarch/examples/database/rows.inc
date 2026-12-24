// =============================================================================
// Project:      asm-linux-maintenance
// File:         rows.inc
// Description:  Stream a single text column from an unbuffered result.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

// Input x19 is the open connection. Keep result in x21, field in x22
// and error in w23 across AAPCS64 calls. On success fall through to flush.
// On failure diagnose before releasing the associated result or connection.
    .macro  perform_operation
    mov     x0, x19
    adr     x1, query
    client_call mysql_query
    mov     w23, w0
    mov     x0, x19
    client_call mysql_errno
    orr     w0, w0, w23
    cbnz    w0, .Lclient_failed
    mov     x0, x19
    client_call mysql_use_result
    cbz     x0, .Lclient_failed
    mov     x21, x0
.Lnext_row:
    mov     x0, x21
    client_call mysql_fetch_row
    cbz     x0, .Lno_row

// The client owns the field until the next fetch. Keep it read-only and
// emit the newline separately. SQL NULL is distinct from an empty string.
    ldr     x22, [x0]
    adr     x0, .Lnull_text
    cmp     x22, #0
    csel    x22, x0, x22, eq
    mov     x0, x22
    bl      strlen
    mov     x2, x0
    mov     x1, x22
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lwrite_error
    mov     x0, #STDOUT
    adr     x1, .Lnewline
    mov     x2, #1
    bl      write_span
    tbz     x0, #63, .Lnext_row
.Lwrite_error:
    mov     w23, #1
    b       .Lfree
.Lno_row:
    mov     x0, x19
    client_call mysql_errno
    mov     w23, w0
    cbz     w0, .Lfree
    mov     x0, x19
    client_call mysql_error
    mov     x2, x0
    adr     x1, .Lerror
    mov     w0, #2
    bl      dprintf
.Lfree:
    mov     x0, x21
    client_call mysql_free_result
    cbnz    w23, .Lfailed
    .endm
    .include "../session.inc"
