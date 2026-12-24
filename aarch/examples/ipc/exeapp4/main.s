// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate browser arguments and environment with a local probe.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
filename:
    .asciz  "browser-probe"
    .equ    filename_len, .-filename
command:
    .asciz  "firefox -new-tab"
site:
    .ifdef  subtree
    .asciz  "http://www.agguro.be"
    .else
    .asciz  "https://www.linuxnasm.be"
    .endif
display:
    .asciz  "DISPLAY=:0"
search:
    .asciz  "PATH=/usr/bin"

    .macro  vectors
    adr     x0, command             // Historical combined argv[0]
    adr     x1, site
    adr     x2, display
    adr     x3, search
    stp     x0, x1, [sp, #-48]!
    stp     xzr, x2, [sp, #16]
    stp     x3, xzr, [sp, #32]
    mov     x1, sp
    add     x2, sp, #24
    .endm
    .include "../exec.inc"
