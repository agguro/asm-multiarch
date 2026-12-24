// =============================================================================
// Project:      asm-linux-maintenance
// File:         session_fixture.s
// Description:  Local client test double with deterministic faults and teardown.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
mode:
    .asciz  "FAULT"
version:
    .asciz  "fixture-9"
error:
    .asciz  "fixture error"
events:
    .ascii  "CEF"
    .section .bss
fault:
    .skip   1
connection:
    .skip   1

    .section .rodata
socket_name:
    .asciz  "./mysql.sock"

    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, %function
\name:
    .endm
    .macro  reject_if code
    adr     x9, fault
    ldrb    w9, [x9]
    cmp     w9, #\code
    b.eq    .Lnull
    .endm

// Trace teardown on stderr independently of the tested output stream.
    .macro  trace offset
    mov     w0, #2
    adr     x1, events+\offset
    mov     x2, #1
    mov     x8, #64                 // Linux write
    svc     #0
    ret
    .endm

// AAPCS64 client doubles use volatile registers and NZCV. The test process
// owns all opaque pointers. Capture FAULT once and return 1 on init failure.
    entry   mysql_server_init
    stp     x29, x30, [sp, #-16]!
    adr     x0, mode
    bl      getenv
    ldp     x29, x30, [sp], #16
    cbz     x0, .Lnull
    ldrb    w0, [x0]
    adr     x1, fault
    strb    w0, [x1]
    cmp     w0, #'L'
    cset    w0, eq
    ret
.Lnull:
    mov     x0, xzr
    ret
    .size   mysql_server_init, .-mysql_server_init

    entry   mysql_init
    reject_if 'I'
    adr     x0, connection
    ret
    .size   mysql_init, .-mysql_init

// Verify handle, empty password, port, socket and flags. Return the original
// handle only on success. No socket is created or opened.
    entry   mysql_real_connect
    reject_if 'C'
    adr     x9, connection
    cmp     x0, x9
    b.ne    .Lnull
    ldrb    w9, [x3]
    cbnz    w9, .Lnull
    cmp     w5, #3306
    b.ne    .Lnull
    cbnz    x7, .Lnull
    cbz     x6, .Lnull
    stp     x0, x30, [sp, #-16]!
    mov     x0, x6
    adr     x1, socket_name
    bl      strcmp
    cmp     w0, #0
    ldp     x0, x30, [sp], #16
    b.ne    .Lnull
    ret
    .size   mysql_real_connect, .-mysql_real_connect

    entry   mysql_get_server_info
    reject_if 'V'
    adr     x0, version
    ret
    .size   mysql_get_server_info, .-mysql_get_server_info

    entry   mysql_error
    adr     x0, error
    ret
    .size   mysql_error, .-mysql_error

    entry   mysql_close
    trace   0
    .size   mysql_close, .-mysql_close

    entry   mysql_server_end
    trace   1
    .size   mysql_server_end, .-mysql_server_end

    .section .note.GNU-stack,"",%progbits

    .section .rodata
statement:
    .ifdef  uuid_fixture
    .asciz  "select uuid()"
first:
    .asciz  "01234567-89ab-1def-8123-456789abcdef"
    .else
    .asciz  "show databases"
first:
    .asciz  "alpha"
    .endif
second:
    .asciz  "test%db"

    .section .bss
    .balign 8
row:
    .skip   8
count:
    .skip   1

    .section .text
// Compare x1 to the expected SQL text. Test the direct return code and
// subsequent client errno independently to catch dropped failures.
    entry   mysql_query
    adr     x9, fault
    ldrb    w9, [x9]
    cmp     w9, #'Q'
    b.eq    .Lreject
    adr     x0, statement
    b       strcmp
.Lreject:
    mov     w0, #1
    ret
    .size   mysql_query, .-mysql_query

    entry   mysql_errno
    adr     x9, fault
    ldrb    w9, [x9]
    cmp     w9, #'E'
    b.eq    .Lreject
    cmp     w9, #'F'
    b.ne    .Lnull
    adr     x9, count
    ldrb    w9, [x9]
    cbz     w9, .Lnull
    mov     w0, #2013               // Lost connection during fetch
    ret
    .size   mysql_errno, .-mysql_errno

    entry   mysql_use_result
    reject_if 'R'
    adr     x0, row
    ret
    .size   mysql_use_result, .-mysql_use_result

// Return the address of a single pointer to immutable field data.
// Reuse that slot on each fetch and return zero on exhaustion or failure.
    entry   mysql_fetch_row
    reject_if 'Z'
    adr     x1, count
    ldrb    w2, [x1]
    adr     x3, first
    cbz     w2, .Lfield
    .ifdef  uuid_fixture
    b       .Lnull
    .else
    reject_if 'F'
    cmp     w2, #1
    b.ne    .Lnull
    adr     x3, second
    cmp     w9, #'N'
    csel    x3, xzr, x3, eq
    .endif
.Lfield:
    add     w2, w2, #1
    strb    w2, [x1]
    adr     x0, row
    str     x3, [x0]
    ret
    .size   mysql_fetch_row, .-mysql_fetch_row

    entry   mysql_free_result
    trace   2
    .size   mysql_free_result, .-mysql_free_result
