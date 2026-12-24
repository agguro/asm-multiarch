# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate browser arguments and environment with a local probe.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    lla     a0, command             # Historical combined argv[0]
    lla     a1, site
    lla     a2, display
    lla     a3, search
    addi    sp, sp, -48
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    sd      zero, 16(sp)
    sd      a2, 24(sp)
    sd      a3, 32(sp)
    sd      zero, 40(sp)
    mv      a1, sp
    addi    a2, sp, 24
    .endm
    .include "../exec.inc"
