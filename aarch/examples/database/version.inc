// =============================================================================
// Project:      asm-linux-maintenance
// File:         version.inc
// Description:  Report the version of a client library without a connection.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../mysql.inc"
    .section .rodata
format:
    .asciz  "MySQL client Version: %s\n"

    .section .text
    .p2align 2

// version_report takes no arguments. Return w0=1 for null or failed
// output, zero for success. Flush before returning to a CRT-free adapter.
// AAPCS64 volatile registers and NZCV may change.
    .type   version_report, %function
version_report:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    initialize_client
    resolve mysql_get_client_info
    client_call mysql_get_client_info
    cbz     x0, .Lbad
    mov     x1, x0
    adr     x0, format
    bl      printf
    tbnz    w0, #31, .Lbad
    mov     x0, xzr
    bl      fflush
    cbz     w0, .Lreturn
.Lbad:
    mov     w0, #1
.Lreturn:
    ldp     x29, x30, [sp], #16
    ret
    .size   version_report, .-version_report
