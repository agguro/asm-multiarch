// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Adolfo Aguas Guerreiro (agguro), original subtree
// Description:  Inspect the initial argument vector with two count conventions.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    DIGITS, 20
    .section .rodata
count:
    .asciz  "argc        : "
program:
    .asciz  "\nProgramname : "
args:
    .asciz  "\nargv[]      : "
space:
    .asciz  " "
newline:
    .asciz  "\n"

    .section .bss
digits:
    .skip   DIGITS+1                // Keep a trailing zero for byte writes

    .section .text
    .p2align 2
// Emit the string at x1. The archive writes individual bytes, while
// the subtree measures the string once and writes a span.
    .macro  emit
    .ifdef  archive
    mov     x21, x1
.Lbyte\@:
    ldrb    w0, [x21]
    cbz     w0, .Ldone\@
    mov     x0, #STDOUT
    mov     x1, x21
    mov     x2, #1
    bl      write_span
    tbnz    x0, #63, .Lerror
    add     x21, x21, #1
    b       .Lbyte\@
.Ldone\@:
    .else
    mov     x0, #STDOUT
    bl      print_stringz
    tbnz    x0, #63, .Lerror
    .endif
    .endm

// Linux entry. Read argc and advance a separate argv cursor so that
// sp remains aligned across calls. Exit 1 for an output error.
    .global _start
    .type   _start, %function
_start:
    ldr     x19, [sp]
    add     x20, sp, #8
    adr     x1, count
    emit
    mov     x0, x19
    .ifdef  archive
    cmp     x0, #0
    cset    x2, ne
    sub     x0, x0, x2              // Exclude the program name if present
    adr     x1, digits+DIGITS
    mov     x2, #10
.Ldigit:
    udiv    x3, x0, x2
    msub    x4, x3, x2, x0
    add     w4, w4, #'0'
    strb    w4, [x1, #-1]!
    mov     x0, x3
    cbnz    x0, .Ldigit
    emit
    .else
    adr     x1, digits
    mov     x2, #DIGITS
    bl      u64toa
    cbnz    x0, .Lerror
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lerror
    .endif
    adr     x1, program
    emit
    cbz     x19, .Largs
    ldr     x1, [x20], #8
    emit
.Largs:
    adr     x1, args
    emit
.Lnext:
    ldr     x1, [x20], #8
    cbz     x1, .Lfinish            // Empty strings still have a pointer
    emit
    .ifdef  archive
    ldr     x1, [x20]
    cbz     x1, .Lfinish
    .endif
    adr     x1, space
    emit
    b       .Lnext
.Lfinish:
    adr     x1, newline
    emit
    mov     x0, #0
    b       .Lexit
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
