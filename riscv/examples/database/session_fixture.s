# =============================================================================
# Project:      asm-linux-maintenance
# File:         session_fixture.s
# Description:  Local client test double with deterministic faults and teardown.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    .type   \name, @function
\name:
    .endm
    .macro  reject_if code
    lla     t0, fault
    lbu     t0, 0(t0)
    li      t6, \code
    beq     t0, t6, .Lnull
    .endm

# Trace teardown on stderr independently of the tested output stream.
    .macro  trace offset
    li      a0, 2
    lla     a1, events+\offset
    li      a2, 1
    li      a7, 64                  # Linux write
    ecall
    ret
    .endm

# LP64D client doubles use volatile registers. The test process
# owns all opaque pointers. Capture FAULT once and return 1 on init failure.
    entry   mysql_server_init
    addi    sp, sp, -16
    sd      ra, 8(sp)
    lla     a0, mode
    call    getenv
    ld      ra, 8(sp)
    addi    sp, sp, 16
    beqz    a0, .Lnull
    lbu     a0, 0(a0)
    lla     a1, fault
    sb      a0, 0(a1)
    li      t6, 'L'
    sub     a0, a0, t6
    seqz    a0, a0
    ret
.Lnull:
    mv      a0, zero
    ret
    .size   mysql_server_init, .-mysql_server_init

    entry   mysql_init
    reject_if 'I'
    lla     a0, connection
    ret
    .size   mysql_init, .-mysql_init

# Verify handle, empty password, port, socket and flags. Return the original
# handle only on success. No socket is created or opened.
    entry   mysql_real_connect
    reject_if 'C'
    lla     t0, connection
    bne     a0, t0, .Lnull
    lbu     t0, 0(a3)
    bnez    t0, .Lnull
    li      t6, 3306
    bne     a5, t6, .Lnull
    bnez    a7, .Lnull
    beqz    a6, .Lnull
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      ra, 8(sp)
    mv      a0, a6
    lla     a1, socket_name
    call    strcmp
    mv      t0, a0
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    bnez    t0, .Lnull
    ret
    .size   mysql_real_connect, .-mysql_real_connect

    entry   mysql_get_server_info
    reject_if 'V'
    lla     a0, version
    ret
    .size   mysql_get_server_info, .-mysql_get_server_info

    entry   mysql_error
    lla     a0, error
    ret
    .size   mysql_error, .-mysql_error

    entry   mysql_close
    trace   0
    .size   mysql_close, .-mysql_close

    entry   mysql_server_end
    trace   1
    .size   mysql_server_end, .-mysql_server_end

    .section .note.GNU-stack,"",@progbits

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
# Compare a1 to the expected SQL text. Test the direct return code and
# subsequent client errno independently to catch dropped failures.
    entry   mysql_query
    lla     t0, fault
    lbu     t0, 0(t0)
    li      t6, 'Q'
    beq     t0, t6, .Lreject
    lla     a0, statement
    tail    strcmp
.Lreject:
    li      a0, 1
    ret
    .size   mysql_query, .-mysql_query

    entry   mysql_errno
    lla     t0, fault
    lbu     t0, 0(t0)
    li      t6, 'E'
    beq     t0, t6, .Lreject
    li      t6, 'F'
    bne     t0, t6, .Lnull
    lla     t0, count
    lbu     t0, 0(t0)
    beqz    t0, .Lnull
    li      a0, 2013                # Lost connection during fetch
    ret
    .size   mysql_errno, .-mysql_errno

    entry   mysql_use_result
    reject_if 'R'
    lla     a0, row
    ret
    .size   mysql_use_result, .-mysql_use_result

# Return the address of a single pointer to immutable field data.
# Reuse that slot on each fetch and return zero on exhaustion or failure.
    entry   mysql_fetch_row
    reject_if 'Z'
    lla     a1, count
    lbu     a2, 0(a1)
    lla     a3, first
    beqz    a2, .Lfield
    .ifdef  uuid_fixture
    j       .Lnull
    .else
    reject_if 'F'
    li      t6, 1
    bne     a2, t6, .Lnull
    lla     a3, second
    li      t6, 'N'
    bne     t0, t6, .Lfield
    mv      a3, zero
    .endif
.Lfield:
    addi    a2, a2, 1
    sb      a2, 0(a1)
    lla     a0, row
    sd      a3, 0(a0)
    ret
    .size   mysql_fetch_row, .-mysql_fetch_row

    entry   mysql_free_result
    trace   2
    .size   mysql_free_result, .-mysql_free_result
