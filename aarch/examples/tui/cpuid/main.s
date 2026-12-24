// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Probe Linux HWCAP_CPUID before displaying the MIDR implementer.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    AT_HWCAP, 16
    .equ    CPUID_BIT, 11

    .section .rodata
unavailable:
    .ascii  "CPU identification is unavailable\n"
    .equ    ERROR_LEN, .-unavailable
hex:
    .ascii  "0123456789ABCDEF"

    .if     ARCHIVE
    .section .data
    .endif
prefix:
    .ascii  "The processor implementer ID is 0x"
    .equ    PREFIX_LEN, .-prefix
    .if     !ARCHIVE
    .section .bss
    .endif
identifier:
    .skip   2
    .if     !ARCHIVE
    .section .rodata
    .endif
suffix:
    .byte   10

    .section .text
    .macro  emit address, length
    mov     w0, #STDOUT
    adr     x1, \address
    mov     x2, #\length
    bl      write_span
    tbnz    x0, #63, .Lerror
    .endm

    .p2align 2
// Linux initial stack. Skip argv and envp to find auxiliary vector pairs.
// Return status 1 on missing permission or output failure.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    add     x10, sp, #16
    add     x10, x10, x9, lsl #3
.Lenv:
    ldr     x9, [x10], #8
    cbnz    x9, .Lenv
.Laux:
    ldp     x9, x11, [x10], #16
    cbz     x9, .Lmissing
    cmp     x9, #AT_HWCAP
    b.ne    .Laux
    .ifdef  MASK_CPUID
    bic     x11, x11, #(1 << CPUID_BIT)
    .endif
    .if     ARCHIVE
    lsr     x11, x11, #CPUID_BIT
    ands    x11, x11, #1
    .else
    tst     x11, #(1 << CPUID_BIT)
    .endif
    b.eq    .Lmissing

    mrs     x9, midr_el1
    lsr     w10, w9, #28            // Implementer occupies bits 31 through 24
    ubfx    w11, w9, #24, #4
    adr     x12, hex
    ldrb    w10, [x12, x10]
    ldrb    w11, [x12, x11]
    adr     x12, identifier
    strb    w10, [x12]
    strb    w11, [x12, #1]
    .if     ARCHIVE
    emit    prefix, PREFIX_LEN+3
    .else
    emit    prefix, PREFIX_LEN
    emit    identifier, 2
    emit    suffix, 1
    .endif
    mov     w0, #0
    b       .Lexit
.Lmissing:
    emit    unavailable, ERROR_LEN
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
