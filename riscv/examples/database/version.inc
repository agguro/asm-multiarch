# =============================================================================
# Project:      asm-linux-maintenance
# File:         version.inc
# Description:  Report the version of a client library without a connection.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../mysql.inc"
    .section .rodata
format:
    .asciz  "MySQL client Version: %s\n"

    .section .text
    .p2align 2

# version_report takes no arguments. Return a0=1 for null or failed
# output, zero for success. Flush before returning to a CRT-free adapter.
# LP64D volatile registers may change.
    .type   version_report, @function
version_report:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    initialize_client
    resolve mysql_get_client_info
    client_call mysql_get_client_info
    beqz    a0, .Lbad
    mv      a1, a0
    lla     a0, format
    call    printf
    bltz    a0, .Lbad
    mv      a0, zero
    call    fflush
    beqz    a0, .Lreturn
.Lbad:
    li      a0, 1
.Lreturn:
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   version_report, .-version_report
