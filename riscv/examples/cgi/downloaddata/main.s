# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Return the linked text section as an attachment named data.bin.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
header:
    .ascii  "Content-type: application/octet-stream\n"
    .ascii  "Content-Disposition: attachment; filename=\"data.bin\"\n\n"
header_end:

    .section .text
    .p2align 2

# Process entry without arguments. Send headers and code bytes to stdout.
# Exit 1 for a returned write error or zero after both transfers.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, header
    lla     a2, header_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lexit

# Link main first. The default GNU ld script defines _etext after
# write_span, so the attachment includes the output routine itself.
    li      a0, STDOUT
    lla     a1, _start
    lla     a2, _etext
    sub     a2, a2, a1
    call    write_span
.Lexit:
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
