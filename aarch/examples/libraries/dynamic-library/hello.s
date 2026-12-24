// =============================================================================
// Project:      asm-linux-maintenance
// File:         hello.s
// Source:       x86_64/examples/tui/basics/dynamic-library/hello.asm
// Description:  Compare direct access, value access and pointer indirection.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
.Lfirst:
    .ascii  "hello from mainprogram!\n"
    .equ    FIRST_SIZE, .-.Lfirst
.Lagain:
    .ascii  "hello again from mainprogram!\n"
    .equ    AGAIN_SIZE, .-.Lagain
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
// Linux entry. Print eight lines using direct bytes, values and slots.
// Exit 1 for any failed write. Access exported data through the GOT.
    .global _start
    .type   _start, %function
_start:
    adr     x0, .Lfirst
    mov     x1, #FIRST_SIZE
    bl      WriteExternalString
    tbnz    x0, #63, .Lfailed
    adrp    x0, :got:hellostring
    ldr     x0, [x0, :got_lo12:hellostring]
    adrp    x19, :got:hellostring.length
    ldr     x19, [x19, :got_lo12:hellostring.length]
    ldr     x1, [x19]
    bl      WriteExternalString
    tbnz    x0, #63, .Lfailed
    bl      GetString
    mov     x2, x1
    mov     x1, x0
    mov     w0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    tbnz    x0, #63, .Lfailed
    bl      WriteInternalString
    tbnz    x0, #63, .Lfailed

    // Change the exported slots directly and then through the setter.
    adrp    x0, :got:hellostring.pointer
    ldr     x0, [x0, :got_lo12:hellostring.pointer]
    adr     x1, .Lagain
    str     x1, [x0]
    mov     x1, #AGAIN_SIZE
    str     x1, [x19]
    bl      WriteInternalString
    tbnz    x0, #63, .Lfailed
    adr     x0, .Lfirst
    mov     x1, #FIRST_SIZE
    bl      SetString
    bl      WriteInternalString
    tbnz    x0, #63, .Lfailed

    // Read through the current slots and finally supply another pair.
    bl      GetStringPointer
    ldr     x0, [x0]
    ldr     x1, [x1]
    bl      WriteExternalString
    tbnz    x0, #63, .Lfailed
    adr     x0, .Laddress
    adr     x1, .Llength
    bl      SetStringPointer
    bl      WriteInternalString
    tbnz    x0, #63, .Lfailed
    mov     w0, wzr
    b       .Lexit
.Lfailed:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
