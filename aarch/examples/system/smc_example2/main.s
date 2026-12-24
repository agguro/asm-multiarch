// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Karsten Scheibler, 2004-AUG-09 (original)
// Description:  Remove four increments and replace the second visit with exit.
// Architecture: AArch64 | Armv8-A Linux process entry
// Source:       https://asm.sourceforge.net/articles/smc.html
// =============================================================================

    .equ    INITIAL, 0
    .include "counter.inc"
    .section .rodata
notice:
    .ascii  "No endless loop here!\n"
    .equ    NOTICE_LEN, .-notice

    .section .text
    .p2align 2

// No inputs. Print 04 and one notice. All editing takes place from
// the original RX text. A rejected permission change exits one.
    .global _start
    .type   _start, %function
_start:
    prepare_counter
    adr     x3, padding
    ldr     w4, [x3]
    stp     w4, w4, [x20, #4]
    stp     w4, w4, [x20, #12]
    add     x21, x20, #40           // Place the notice after the counter.
    adr     x3, .Lnotice
    ldp     x4, x5, [x3]
    stp     x4, x5, [x21]
    protect READ_EXEC
    adr     x19, .Lresult
    br      x20
.Lresult:
    observe
    adr     x1, notice
    mov     x0, #STDOUT
    blr     x21
    protect READ_WRITE
    adr     x3, .Lstop
    ldp     x4, x5, [x3]
    stp     x4, x5, [x21]
    protect READ_EXEC
    br      x21
    finish
.Lnotice:
    mov     x2, #NOTICE_LEN
    mov     x8, #SYS_WRITE
    svc     #0
    ret
.Lstop:
    mov     x0, #0
    mov     x8, #SYS_EXIT
    svc     #0
    nop
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
