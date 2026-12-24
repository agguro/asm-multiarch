// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Open or create a SQLite database and report extended errors.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Linux entry, no arguments. x19 owns the database handle and w20 holds
// the SQLite code until converted to an exit status (0 success, 1 failure).
    .global _start
    .type   _start, %function
_start:
    adr     x0, filename
    adr     x1, handle
    bl      sqlite3_open
    mov     w20, w0
    adr     x19, handle
    ldr     x19, [x19]
    cbnz    w20, .Lopen_error
    adr     x0, opened
    bl      puts
    lsr     w20, w0, #31
    mov     x0, x19
    bl      sqlite3_close
    cbz     w0, .Lfinish
    mov     w20, w0                 // A busy handle remains valid.
    b       .Ldiagnose
.Lopen_error:
    adr     x0, failed
    bl      puts
.Ldiagnose:
    cbz     x19, .Lno_handle
    mov     x0, x19
    bl      sqlite3_extended_errcode
    mov     w20, w0
    mov     x0, x19
    bl      sqlite3_errmsg
    b       .Lprint
.Lno_handle:
    mov     w0, w20
    bl      sqlite3_errstr
.Lprint:
    mov     x2, x0
    mov     w1, w20
    adr     x0, diagnostic
    bl      printf                  // Message lifetime ends at close.
    mov     x0, x19
    bl      sqlite3_close_v2
    mov     w20, #1
.Lfinish:
    adr     x0, references
    bl      puts
    tbnz    w0, #31, .Lbad
    mov     x0, xzr
    bl      fflush
    cbz     w0, .Lexit
.Lbad:
    mov     w20, #1
.Lexit:
    mov     w0, w20
    bl      exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
