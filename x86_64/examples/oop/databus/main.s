# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Compose a databus from eight bits beside a standalone bit.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "oop/databus.inc"
    .equ    SYS_exit, 60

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
    .type   _start, @function
_start:
    bit_bind a, on_changed, single_changed
    bit_call a, bit_set
    bit_call a, bit_reset
    bit_call a, bit_invert
    bit_call a, bit_get
    cmpb    $1, %dl
    jne     .Lerror
    movb    $1, %dl
    bit_call a, bit_load
    jc      .Lerror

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
    jnc     .Lerror                     # Every lane starts independently low
    bus_call bus, \index, bit_reset
    jnc     .Lerror
    bus_call bus, \index, bit_invert
    jnc     .Lerror
    bus_call bus, \index, bit_get
    cmpb    $1, %dl
    jne     .Lerror
    .ifdef  all_events
    movb    $0, %dl
    bus_call bus, \index, bit_load
    jnc     .Lerror
    bus_call bus, \index, bit_load
    jc      .Lerror                     # Same value still fires OnReset
    .endif
    .endr
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     Event handlers
# Input:        rdi = affected object, ignored for these fixed messages.
# Output:       One message to stdout, exit 1 if writing fails.
# Clobbers:     SysV caller-saved registers and flags.
    .macro  handler name, message
    .type   \name, @function
    .set    \name, .
    leaq    \message(%rip), %rsi
    movl    $\message\()_len, %edx
    jmp     .Loutput
    .size   \name, .-\name
    .endm

    handler single_changed, single
    handler bus_changed, multiple
    .ifdef  all_events
    handler bus_set, high
    handler bus_reset, low
    .endif
.Loutput:
    subq    $8, %rsp
    movl    $1, %edi
    call    write_span
    addq    $8, %rsp
    testq   %rax, %rax
    js      .Lerror
    ret

    .section .note.GNU-stack,"",@progbits
