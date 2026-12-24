// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Report the connected server's version using mysql_get_server_info.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
format:
    .asciz  "MySQL server info: %s\n"

    .macro  resolve_operation
    resolve mysql_get_server_info
    .endm
    .macro  perform_operation
    mov     x0, x19
    client_call mysql_get_server_info
    cbz     x0, .Lclient_failed
    mov     x1, x0
    adr     x0, format
    bl      printf
    tbnz    w0, #31, .Lfailed
    .endm
    .include "../session.inc"
