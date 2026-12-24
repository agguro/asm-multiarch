// =============================================================================
// Project:      asm-linux-maintenance
// File:         pagesize.s
// Description:  Probe anonymous mapping alignment with doubling spans.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       https://stackoverflow.com/questions/3351940/detecting-the-memory-page-size/3351960#3351960
// =============================================================================

    .equ    SYS_MMAP, 222
    .equ    SYS_MUNMAP, 215
    .equ    PRIVATE_ANON, 0x22
    .equ    EINVAL, 22
    .section .text
    .p2align 2
// No input. Return page size or -1 in x0. Clobbers x1–x8 and NZCV.
// Probe only our own inaccessible mappings. Never unmap a half twice.
    .global pagesize
    .type   pagesize, %function
pagesize:
    mov     x6, #1
.Lprobe:
    mov     x0, #0
    lsl     x1, x6, #1
    mov     x2, #0                  // PROT_NONE
    mov     x3, #PRIVATE_ANON
    mov     x4, #-1
    mov     x5, #0
    mov     x8, #SYS_MMAP
    svc     #0
    tbnz    x0, #63, .Lfailed
    mov     x7, x0
    add     x0, x7, x6
    mov     x1, x6
    mov     x8, #SYS_MUNMAP
    svc     #0
    mov     x5, x0
    mov     x0, x7
    cbz     x5, .Lrelease           // Only the first half remains
    lsl     x1, x6, #1              // Midpoint rejected, release full span
.Lrelease:
    mov     x8, #SYS_MUNMAP
    svc     #0
    cbnz    x0, .Lfailed
    mov     x0, x6
    cbz     x5, .Ldone
    cmn     x5, #EINVAL
    b.ne    .Lfailed
    lsl     x6, x6, #1
    tbz     x6, #62, .Lprobe        // Keep doubled span representable
.Lfailed:
    mov     x0, #-1
.Ldone:
    ret
    .size   pagesize, .-pagesize

    .section .note.GNU-stack,"",%progbits
