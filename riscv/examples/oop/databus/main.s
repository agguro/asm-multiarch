# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Compose a databus from eight bits beside a standalone bit.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "oop/databus.inc"
    .include "linux.inc"

    .section .data
    bit_object a
    databus bus

    .section .rodata
single:
    .ascii  "bit has changed\n"
single_end:
multiple:
    .ascii  "databus has changed\n"
multiple_end:
    .ifdef  all_events
high:
    .ascii  "set\n"
high_end:
low:
    .ascii  "reset\n"
low_end:
    .endif

    .section .text
    .global _start
    .type   _start, @function
_start:
    bit_bind a, on_changed, single_changed
    bit_call a, bit_set
    bit_call a, bit_reset
    bit_call a, bit_invert
    bit_call a, bit_get
    li      t6, 1
    bne     a0, t6, .Lerror
    li      a1, 1
    bit_call a, bit_load
    bnez    a1, .Lerror

    .ifndef all_events
    bus_bind bus, 0, on_changed, bus_changed
    .endif
    .irp    index, 0, 1, 2, 3, 4, 5, 6, 7
    .ifdef  all_events
    bus_bind bus, \index, on_changed, bus_changed
    bus_bind bus, \index, on_set, bus_set
    bus_bind bus, \index, on_reset, bus_reset
    .endif
    bus_call bus, \index, bit_set
    beqz    a1, .Lerror                 # Every lane starts independently low
    bus_call bus, \index, bit_reset
    beqz    a1, .Lerror
    bus_call bus, \index, bit_invert
    beqz    a1, .Lerror
    bus_call bus, \index, bit_get
    li      t6, 1
    bne     a0, t6, .Lerror
    .ifdef  all_events
    li      a1, 0
    bus_call bus, \index, bit_load
    beqz    a1, .Lerror
    li      a1, 0                   # Reload after volatile callback state
    bus_call bus, \index, bit_load
    bnez    a1, .Lerror                 # Same value still fires OnReset
    .endif
    .endr
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Fixed-message handlers ignore the instance in a0. Any write
# failure ends the example with status one.
    .macro  handler name, message
    .type   \name, @function
\name:
    lla     a1, \message
    lla     a2, \message\()_end
    sub     a2, a2, a1
    j       .Loutput
    .size   \name, .-\name
    .endm
    handler single_changed, single
    handler bus_changed, multiple
    .ifdef  all_events
    handler bus_set, high
    handler bus_reset, low
    .endif
.Loutput:
    addi    sp, sp, -16
    sd      ra, 0(sp)
    li      a0, STDOUT
    call    write_span
    ld      ra, 0(sp)
    addi    sp, sp, 16
    bltz    a0, .Lerror
    ret

    .section .note.GNU-stack,"",@progbits
