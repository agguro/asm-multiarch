// =============================================================================
// Project:      asm-linux-maintenance
// File:         provider_probe.s
// Description:  Check preserved registers and emit seeded provider results.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   16                      // Seed and number of draws
result:
    .skip   8
    .section .text
    .p2align 2
// Feed fixed-size regular-file records. Return the initial seed result
// followed by each sample. Exit one for malformed input or ABI failure.
    .global _start
    .type   _start, %function
_start:
    .irp    reg, x19,x20,x21,x22,x23,x24,x25,x26,x27,x28,x29
    ldr     \reg, =0x1234567887654321
    .endr
    mov     x0, #42
    bl      init_entropy
    bl      get_random_number
    ldr     x9, =0x1234567887654321
    .irp    reg, x19,x20,x21,x22,x23,x24,x25,x26,x27,x28,x29
    cmp     \reg, x9
    b.ne    .Lbad
    .endr
    adr     x19, record
    adr     x20, result
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lbad
    ldp     x0, x21, [x19]
    cmp     x21, #1024
    b.hi    .Lbad
    bl      init_entropy
    b       .Lwrite
.Ldraw:
    bl      get_random_number
    .ifdef  constant_provider
    tbz     x21, #0, .Lwrite
    mov     w0, w0                  // Alternate quadword and dword reads
    .endif
.Lwrite:
    str     x0, [x20]
    mov     w0, #STDOUT
    mov     x1, x20
    mov     x2, #8
    bl      write_span
    cmp     x0, #8
    b.ne    .Lbad
    cbz     x21, .Lread
    sub     x21, x21, #1
    b       .Ldraw
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
