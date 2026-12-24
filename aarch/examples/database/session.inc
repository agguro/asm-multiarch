// =============================================================================
// Project:      asm-linux-maintenance
// File:         session.inc
// Description:  Manage one local MySQL session and unwind acquired resources.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../mysql.inc"
    .section .rodata
.Loption:
    .asciz  "--local"
.Lhost:
    .asciz  "localhost"
.Laccount:
    .asciz  "asm_fixture"
.Lempty:
    .asciz  ""
.Lsocket:
    .asciz  "./mysql.sock"
.Lusage:
    .asciz  "Use --local only in a disposable fixture directory.\n"
.Llibrary:
    .asciz  "MySQL library could not be initialized\n"
.Lobject:
    .asciz  "MySQL init object failed\n"
.Lerror:
    .asciz  "MySQL error: %s\n"

    .section .text
    .p2align 2
// Linux initial stack supplies argc and argv. Reject other arguments before
// loading a client. Exit 2 for usage, 1 for client or output failure, else 0.
// x19 holds the opaque connection and w20 keeps status across cleanup.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lhelp
    ldr     x0, [sp, #16]
    adr     x1, .Loption
    bl      strcmp
    cbnz    w0, .Lhelp
    initialize_client
    resolve mysql_server_init
    resolve mysql_init
    resolve mysql_real_connect
    resolve mysql_error
    resolve mysql_close
    resolve mysql_server_end
    resolve_operation

    mov     w0, wzr
    mov     x1, xzr
    mov     x2, xzr
    client_call mysql_server_init
    cbnz    w0, .Linit_failed
    mov     x0, xzr
    client_call mysql_init
    cbz     x0, .Lobject_failed
    mov     x19, x0

// All eight arguments fit in AAPCS64 registers. Only query examples
// select the fixture database. The server version needs no default schema.
    adr     x1, .Lhost
    adr     x2, .Laccount
    adr     x3, .Lempty
    .ifdef  query
    mov     x4, x2
    .else
    mov     x4, xzr
    .endif
    mov     w5, #3306
    adr     x6, .Lsocket
    mov     x7, xzr
    client_call mysql_real_connect
    cmp     x0, x19
    b.ne    .Lclient_failed
    perform_operation
    mov     x0, xzr
    bl      fflush
    cmp     w0, #0
    cset    w20, ne
    b       .Lclose

.Lclient_failed:
    mov     x0, x19
    client_call mysql_error
    mov     x2, x0
    adr     x1, .Lerror
    mov     w0, #2
    bl      dprintf
.Lfailed:
    mov     w20, #1
.Lclose:
    mov     x0, x19
    client_call mysql_close
.Lend:
    client_call mysql_server_end
.Lexit:
    mov     w0, w20
    bl      exit

.Lobject_failed:
    adr     x1, .Lobject
    mov     w0, #2
    bl      dprintf
    mov     w20, #1
    b       .Lend
.Lhelp:
    adr     x1, .Lusage
    mov     w20, #2
    b       .Ldiagnose
.Linit_failed:
    adr     x1, .Llibrary
    mov     w20, #1
.Ldiagnose:
    mov     w0, #2
    bl      dprintf
    b       .Lexit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
