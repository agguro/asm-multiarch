# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report the connected server's version using mysql_get_server_info.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
format:
    .asciz  "MySQL server info: %s\n"

    .macro  resolve_operation
    resolve mysql_get_server_info
    .endm
    .macro  perform_operation
    mv      a0, s1
    client_call mysql_get_server_info
    beqz    a0, .Lclient_failed
    mv      a1, a0
    lla     a0, format
    call    printf
    bltz    a0, .Lfailed
    .endm
    .include "../session.inc"
