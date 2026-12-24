// =============================================================================
// Project:      asm-linux-maintenance
// File:         databus.inc
// Description:  Compose eight bit instances and address methods via a bus table.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    adr     x0, \name
    ldr     x0, [x0, #(8*\lane)]
    .endm

// The lane pointer leads to the same method slot used by bit_call.
    .macro  bus_call name, lane, method
    bus_address \name, \lane
    add     x0, x0, #\method
    ldr     x9, [x0]
    blr     x9
    .endm

// Only event slots may be rebound. In particular OnSet is distinct
// from the Set method, which must remain callable after registration.
    .macro  bus_bind name, lane, event, handler
    .if     (\event != on_changed) && (\event != on_set) && (\event != on_reset)
    .error  "bus callback requires an event slot"
    .endif
    bus_address \name, \lane
    adr     x9, \handler
    str     x9, [x0, #\event]
    .endm
