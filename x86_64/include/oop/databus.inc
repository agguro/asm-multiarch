# =============================================================================
# Project:      asm-linux-maintenance
# File:         databus.inc
# Description:  Compose eight bit instances and address methods via a bus table.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "oop/bit.inc"

    .macro  databus name
    .balign 8
    .set    \name, .
    .irp    lane, 0, 1, 2, 3, 4, 5, 6, 7
    .quad   \name\()_bit\lane
    .endr
    .irp    lane, 0, 1, 2, 3, 4, 5, 6, 7
    bit_object \name\()_bit\lane
    .endr
    .endm

    .macro  bus_address name, lane
    .if     (\lane < 0) || (\lane > 7)
    .error  "bus bit index outside 0..7"
    .endif
    movq    \name+8*\lane(%rip), %rax
    .endm

    .macro  bus_call name, lane, method
    bus_address \name, \lane
    leaq    \method(%rax), %rax
    call    *(%rax)
    .endm

    .macro  bus_bind name, lane, event, handler
    .if     (\event != on_changed) && (\event != on_set) && (\event != on_reset)
    .error  "bus callback requires an event slot"
    .endif
    bus_address \name, \lane
    leaq    \handler(%rip), %rdx
    movq    %rdx, \event(%rax)
    .endm
