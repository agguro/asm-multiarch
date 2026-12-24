# =============================================================================
# Project:      asm-linux-maintenance
# File:         libhello.s
# Source:       x86_64/examples/tui/basics/dynamic-library/libhello.asm
# Description:  Return string values or addresses of the slots holding them.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .data
    .global hellostring
    .type   hellostring, @object
hellostring:
    .ascii  "hello from the library...\n"
    .equ    LENGTH, .-hellostring
    .size   hellostring, LENGTH
    .balign 8
    .global hellostring.length
    .type   hellostring.length, @object
hellostring.length:
    .quad   LENGTH
    .size   hellostring.length, 8
    .global hellostring.pointer
    .type   hellostring.pointer, @object
hellostring.pointer:
    .quad   hellostring
    .size   hellostring.pointer, 8

    .if REDIRECT
# Keep mutable slot addresses in ordinary data. The loader's GOT
# remains protected after relocation, even when the caller redirects.
.Lpointer_slot:
    .quad   hellostring.pointer
.Llength_slot:
    .quad   hellostring.length
    .endif

    .section .text

    .include "linux.inc"
    .p2align 2
# GetStringPointer returns writable pointer and length slot addresses
# in a0 and a1. The DSO binds internal references locally.
    .global GetStringPointer
    .type   GetStringPointer, @function
GetStringPointer:
    .if REDIRECT
    lla     a0, .Lpointer_slot
    ld      a0, 0(a0)
    lla     a1, .Llength_slot
    ld      a1, 0(a1)
    .else
    lla     a0, hellostring.pointer
    lla     a1, hellostring.length
    .endif
    ret
    .size   GetStringPointer, .-GetStringPointer

# GetString returns the borrowed bytes a0 and current count a1.
    .global GetString
    .type   GetString, @function
GetString:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    call    GetStringPointer
    ld      a0, 0(a0)
    ld      a1, 0(a1)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   GetString, .-GetString

# SetString stores readable bytes a0 and length a1 through the current
# pair of slots. No return value. Clobber volatile registers.
    .global SetString
    .type   SetString, @function
SetString:
    addi    sp, sp, -32
    sd      ra, 8(sp)
    sd      a0, 16(sp)
    sd      a1, 24(sp)
    call    GetStringPointer
    ld      a2, 16(sp)
    ld      a3, 24(sp)
    sd      a2, 0(a0)
    sd      a3, 0(a1)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    ret
    .size   SetString, .-SetString

# SetStringPointer retains slot addresses a0 and a1 in redirect mode.
# Copy mode takes a snapshot. No return value. Clobber volatile registers.
    .global SetStringPointer
    .type   SetStringPointer, @function
SetStringPointer:
    .if REDIRECT
    lla     a2, .Lpointer_slot
    sd      a0, 0(a2)
    sd      a1, 8(a2)
    ret
    .else
    ld      a0, 0(a0)
    ld      a1, 0(a1)
    j       SetString
    .endif
    .size   SetStringPointer, .-SetStringPointer

# WriteInternalString takes no arguments. Fetch the current value
# then tail-call the external writer. Return raw write result in a0.
    .global WriteInternalString
    .type   WriteInternalString, @function
WriteInternalString:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    call    GetString
    ld      ra, 8(sp)
    addi    sp, sp, 16
    j       WriteExternalString
    .size   WriteInternalString, .-WriteInternalString

# WriteExternalString takes bytes a0 and count a1. Return the raw
# result of a single write in a0. Clobber a0-a2 and a7.
    .global WriteExternalString
    .type   WriteExternalString, @function
WriteExternalString:
    mv      a2, a1
    mv      a1, a0
    li      a0, STDOUT
    li      a7, SYS_WRITE
    ecall
    ret
    .size   WriteExternalString, .-WriteExternalString

    .section .note.GNU-stack,"",@progbits
