# =============================================================================
# Project:      asm-linux-maintenance
# File:         session.inc
# Description:  Manage one local MySQL session and unwind acquired resources.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
# Linux initial stack supplies argc and argv. Reject other arguments before
# loading a client. Exit 2 for usage, 1 for client or output failure, else 0.
# s1 holds the opaque connection and s2 keeps status across cleanup.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lhelp
    ld      a0, 16(sp)
    lla     a1, .Loption
    call    strcmp
    bnez    a0, .Lhelp
    initialize_client
    resolve mysql_server_init
    resolve mysql_init
    resolve mysql_real_connect
    resolve mysql_error
    resolve mysql_close
    resolve mysql_server_end
    resolve_operation

    mv      a0, zero
    mv      a1, zero
    mv      a2, zero
    client_call mysql_server_init
    bnez    a0, .Linit_failed
    mv      a0, zero
    client_call mysql_init
    beqz    a0, .Lobject_failed
    mv      s1, a0

# All eight arguments fit in LP64D registers. Only query examples
# select the fixture database. The server version needs no default schema.
    lla     a1, .Lhost
    lla     a2, .Laccount
    lla     a3, .Lempty
    .ifdef  query
    mv      a4, a2
    .else
    mv      a4, zero
    .endif
    li      a5, 3306
    lla     a6, .Lsocket
    mv      a7, zero
    client_call mysql_real_connect
    bne     a0, s1, .Lclient_failed
    perform_operation
    mv      a0, zero
    call    fflush
    snez    s2, a0
    j       .Lclose

.Lclient_failed:
    mv      a0, s1
    client_call mysql_error
    mv      a2, a0
    lla     a1, .Lerror
    li      a0, 2
    call    dprintf
.Lfailed:
    li      s2, 1
.Lclose:
    mv      a0, s1
    client_call mysql_close
.Lend:
    client_call mysql_server_end
.Lexit:
    mv      a0, s2
    call    exit

.Lobject_failed:
    lla     a1, .Lobject
    li      a0, 2
    call    dprintf
    li      s2, 1
    j       .Lend
.Lhelp:
    lla     a1, .Lusage
    li      s2, 2
    j       .Ldiagnose
.Linit_failed:
    lla     a1, .Llibrary
    li      s2, 1
.Ldiagnose:
    li      a0, 2
    call    dprintf
    j       .Lexit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
