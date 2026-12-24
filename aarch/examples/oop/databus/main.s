// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Compose a databus from eight bits beside a standalone bit.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "oop/databus.inc"
    .include "linux.inc"

    .section .data
    bit_object a
    databus bus

    .section .rodata
single:
    .ascii  "bit has changed\n"
    .equ    single_len, .-single
multiple:
    .ascii  "databus has changed\n"
    .equ    multiple_len, .-multiple
    .ifdef  all_events
high:
    .ascii  "set\n"
    .equ    high_len, .-high
low:
    .ascii  "reset\n"
    .equ    low_len, .-low
    .endif

    .section .text
    .global _start
    .type   _start, %function
_start:
    bit_bind a, on_changed, single_changed
    bit_call a, bit_set
    bit_call a, bit_reset
    bit_call a, bit_invert
    bit_call a, bit_get
    cmp     w0, #1
    b.ne    .Lerror
    mov     w1, #1
    bit_call a, bit_load
    b.cs      .Lerror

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
    b.cc    .Lerror                     // Every lane starts independently low
    bus_call bus, \index, bit_reset
    b.cc    .Lerror
    bus_call bus, \index, bit_invert
    b.cc    .Lerror
    bus_call bus, \index, bit_get
    cmp     w0, #1
    b.ne    .Lerror
    .ifdef  all_events
    mov     w1, #0
    bus_call bus, \index, bit_load
    b.cc    .Lerror
    mov     w1, #0                     // Reload after volatile callback state
    bus_call bus, \index, bit_load
    b.cs      .Lerror                     // Same value still fires OnReset
    .endif
    .endr
    mov     w0, #0
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Fixed-message handlers ignore the instance in x0. Any write
// failure ends the example with status one.
    .macro  handler name, message
    .type   \name, %function
\name:
    adr     x1, \message
    mov     x2, #\message\()_len
    b       .Loutput
    .size   \name, .-\name
    .endm
    handler single_changed, single
    handler bus_changed, multiple
    .ifdef  all_events
    handler bus_set, high
    handler bus_reset, low
    .endif
.Loutput:
    str     x30, [sp, #-16]!
    mov     w0, #STDOUT
    bl      write_span
    ldr     x30, [sp], #16
    tbnz    x0, #63, .Lerror
    ret

    .section .note.GNU-stack,"",%progbits
