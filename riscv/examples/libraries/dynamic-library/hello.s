# =============================================================================
# Project:      asm-linux-maintenance
# File:         hello.s
# Source:       x86_64/examples/tui/basics/dynamic-library/hello.asm
# Description:  Compare direct access, value access and pointer indirection.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
.Lfirst:
    .ascii  "hello from mainprogram!\n"
.Lfirst_end:
.Lagain:
    .ascii  "hello again from mainprogram!\n"
.Lagain_end:
.Lend:
    .ascii  "end program\n"
    .equ    END_SIZE, .-.Lend
    .section .data
    .balign 8
.Laddress:
    .quad   .Lend
.Llength:
    .quad   END_SIZE

    .section .text

    .include "linux.inc"
    .p2align 2
# Linux entry. Print eight lines using direct bytes, values and slots.
# Exit 1 for any failed write. Access exported data through the GOT.
    .global _start
    .type   _start, @function
_start:
    lla     a0, .Lfirst
    lla     a1, .Lfirst_end
    sub     a1, a1, a0
    call    WriteExternalString
    bltz    a0, .Lfailed
    la      a0, hellostring
    la      s1, hellostring.length
    ld      a1, 0(s1)
    call    WriteExternalString
    bltz    a0, .Lfailed
    call    GetString
    mv      a2, a1
    mv      a1, a0
    li      a0, STDOUT
    li      a7, SYS_WRITE
    ecall
    bltz    a0, .Lfailed
    call    WriteInternalString
    bltz    a0, .Lfailed

# Change the exported slots directly and then through the setter.
    la      a0, hellostring.pointer
    lla     a1, .Lagain
    sd      a1, 0(a0)
    lla     a2, .Lagain_end
    sub     a1, a2, a1
    sd      a1, 0(s1)
    call    WriteInternalString
    bltz    a0, .Lfailed
    lla     a0, .Lfirst
    lla     a1, .Lfirst_end
    sub     a1, a1, a0
    call    SetString
    call    WriteInternalString
    bltz    a0, .Lfailed

# Read through the current slots and finally supply another pair.
    call    GetStringPointer
    ld      a0, 0(a0)
    ld      a1, 0(a1)
    call    WriteExternalString
    bltz    a0, .Lfailed
    lla     a0, .Laddress
    lla     a1, .Llength
    call    SetStringPointer
    call    WriteInternalString
    bltz    a0, .Lfailed
    mv      a0, zero
    j       .Lexit
.Lfailed:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
