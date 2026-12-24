// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Credits:      Buffer clearing adapted from GunnerInc (DreamInCode).
// Description:  Echo a bounded line and drain excess input through LF or EOF.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    LIMIT, 15
    .equ    LF, 10
    .include "linux.inc"

    .section .rodata
.Lprompt:
    .if     ARCHIVE
    .ascii  "Enter some text, only first 15 characters will be replied: "
    .else
    .ascii  "Enter text (max 15 chars): "
    .endif
    .equ    PROMPT_SIZE, . - .Lprompt

    .section .bss
.Lline:
    .skip   LIMIT + 1
.Lscratch:
    .skip   1

    .section .text
    .p2align 2
// Linux entry. Retain up to 15 bytes from one line and drain to LF or EOF.
// Read a byte per syscall so a following line remains available. Exit 1
// on a reported I/O failure and 0 after a successful echo.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #STDOUT
    adr     x1, .Lprompt
    mov     x2, #PROMPT_SIZE
    bl      write_span
    tbnz    x0, #63, .Lerror
    adr     x19, .Lline
    mov     x20, #0
.Lnext:
    add     x1, x19, x20
    .if     !ARCHIVE
    adr     x3, .Lscratch
    cmp     x20, #LIMIT
    csel    x1, x3, x1, eq          // Archive instead reuses slot sixteen
    .endif
.Lread:
    mov     w0, #STDIN
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lerror
    cbz     x0, .Lecho
    ldrb    w3, [x1]
    cmp     w3, #LF
    b.eq    .Lecho
    cmp     x20, #LIMIT
    cinc    x20, x20, lo
    b       .Lnext
.Lecho:
    mov     w3, #LF
    strb    w3, [x19, x20]
    add     x2, x20, #1
    mov     x1, x19
    mov     w0, #STDOUT
    bl      write_span
    lsr     x0, x0, #63
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
