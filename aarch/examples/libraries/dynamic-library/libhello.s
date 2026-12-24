// =============================================================================
// Project:      asm-linux-maintenance
// File:         libhello.s
// Source:       x86_64/examples/tui/basics/dynamic-library/libhello.asm
// Description:  Return string values or addresses of the slots holding them.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .data
    .global hellostring
    .type   hellostring, %object
hellostring:
    .ascii  "hello from the library...\n"
    .equ    LENGTH, .-hellostring
    .size   hellostring, LENGTH
    .balign 8
    .global hellostring.length
    .type   hellostring.length, %object
hellostring.length:
    .quad   LENGTH
    .size   hellostring.length, 8
    .global hellostring.pointer
    .type   hellostring.pointer, %object
hellostring.pointer:
    .quad   hellostring
    .size   hellostring.pointer, 8

    .if REDIRECT
    // Keep mutable slot addresses in ordinary data. The loader's GOT
    // remains protected after relocation, even when the caller redirects.
.Lpointer_slot:
    .quad   hellostring.pointer
.Llength_slot:
    .quad   hellostring.length
    .endif

    .section .text

    .include "linux.inc"
    .p2align 2
// GetStringPointer returns writable pointer and length slot addresses
// in x0 and x1. The DSO binds internal references locally.
    .global GetStringPointer
    .type   GetStringPointer, %function
GetStringPointer:
    .if REDIRECT
    ldr     x0, .Lpointer_slot
    ldr     x1, .Llength_slot
    .else
    adr     x0, hellostring.pointer
    adr     x1, hellostring.length
    .endif
    ret
    .size   GetStringPointer, .-GetStringPointer

// GetString returns the borrowed bytes x0 and current count x1.
    .global GetString
    .type   GetString, %function
GetString:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    bl      GetStringPointer
    ldr     x0, [x0]
    ldr     x1, [x1]
    ldp     x29, x30, [sp], #16
    ret
    .size   GetString, .-GetString

// SetString stores readable bytes x0 and length x1 through the current
// pair of slots. No return value. Clobber volatile registers.
    .global SetString
    .type   SetString, %function
SetString:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x0, x1, [sp, #16]
    bl      GetStringPointer
    ldp     x2, x3, [sp, #16]
    str     x2, [x0]
    str     x3, [x1]
    ldp     x29, x30, [sp], #32
    ret
    .size   SetString, .-SetString

// SetStringPointer retains slot addresses x0 and x1 in redirect mode.
// Copy mode takes a snapshot. No return value. Clobber volatile registers.
    .global SetStringPointer
    .type   SetStringPointer, %function
SetStringPointer:
    .if REDIRECT
    adr     x2, .Lpointer_slot
    stp     x0, x1, [x2]
    ret
    .else
    ldr     x0, [x0]
    ldr     x1, [x1]
    b       SetString
    .endif
    .size   SetStringPointer, .-SetStringPointer

// WriteInternalString takes no arguments. Fetch the current value
// then tail-call the external writer. Return raw write result in x0.
    .global WriteInternalString
    .type   WriteInternalString, %function
WriteInternalString:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    bl      GetString
    ldp     x29, x30, [sp], #16
    b       WriteExternalString
    .size   WriteInternalString, .-WriteInternalString

// WriteExternalString takes bytes x0 and count x1. Return the raw
// result of a single write in x0. Clobber x0-x2 and x8.
    .global WriteExternalString
    .type   WriteExternalString, %function
WriteExternalString:
    mov     x2, x1
    mov     x1, x0
    mov     w0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    ret
    .size   WriteExternalString, .-WriteExternalString

    .section .note.GNU-stack,"",%progbits
