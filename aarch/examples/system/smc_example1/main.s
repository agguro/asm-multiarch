// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Karsten Scheibler, 2004-AUG-09. AMD64 by agguro, 2023-OCT-21.
// Description:  Compare a PC-relative greeting with a pointer literal.
// Architecture: AArch64 | Armv8-A Linux process entry
// Source:       https://asm.sourceforge.net/articles/smc.html
// =============================================================================

    .include "page.inc"
    .section .rodata
first:
    .ascii  "Hello World!\n"
    .equ    FIRST_LEN, .-first
second:
    .ascii  "This code was modified!\n"
    .equ    SECOND_LEN, .-second
failure:
    .ascii  "syscall mprotect error\n"
    .equ    FAILURE_LEN, .-failure

    .section .text
    .p2align 2

// No inputs. Write once in place. Replace the first two instructions
// of the duplicate and append a return. x19 retains the private base.
// Exit zero after the second greeting or one on mprotect failure.
    .global _start
    .type   _start, %function
_start:
    adr     x1, first
    mov     x2, #FIRST_LEN
    mov     x0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
.Lend:
    adr     x19, page
    adr     x3, _start
    ldp     x4, x5, [x3]
    ldr     w6, [x3, #16]
    stp     x4, x5, [x19]
    str     w6, [x19, #16]
    adr     x3, .Lreturn
    ldr     w4, [x3]
    str     w4, [x19, #20]
    adr     x3, .Lreplacement
    ldr     x4, [x3]
    str     x4, [x19]
    adr     x3, second
    .ifdef  LITERAL
    str     x3, [x19, #24]
    .else
    ldp     x4, x5, [x3]
    ldr     x6, [x3, #16]
    stp     x4, x5, [x19, #24]
    str     x6, [x19, #40]
    .endif
    protect READ_EXEC
    blr     x19
    finish
.Lreturn:
    ret
.Lreplacement:
    .ifdef  LITERAL
    ldr     x1, .+24                // Pointer immediately after RET.
    .else
    adr     x1, .+24                // Inline greeting immediately after RET.
    .endif
    mov     x2, #SECOND_LEN
    .if     (.Lend-_start != 20) || (SECOND_LEN != 24)
    .error  "Check fixed instruction and message sizes"
    .endif
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
