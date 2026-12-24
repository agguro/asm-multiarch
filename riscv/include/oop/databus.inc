# =============================================================================
# Project:      asm-linux-maintenance
# File:         databus.inc
# Description:  Compose eight bit instances and address methods via a bus table.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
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
    lla     a0, \name
    ld      a0, (8*\lane)(a0)
    .endm

# The lane pointer leads to the same method slot used by bit_call.
    .macro  bus_call name, lane, method
    bus_address \name, \lane
    addi    a0, a0, \method
    ld      t0, 0(a0)
    jalr    t0
    .endm

# Only event slots may be rebound. In particular OnSet is distinct
# from the Set method, which must remain callable after registration.
    .macro  bus_bind name, lane, event, handler
    .if     (\event != on_changed) && (\event != on_set) && (\event != on_reset)
    .error  "bus callback requires an event slot"
    .endif
    bus_address \name, \lane
    lla     t0, \handler
    sd      t0, \event(a0)
    .endm
