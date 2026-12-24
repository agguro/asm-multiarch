// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Return key samples or exercise mappings and interrupted delays.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_SETITIMER, 103
    .equ    SIGALRM, 14
    .equ    PROJECTS, 258
    .equ    PAGES, 128

    .section .rodata
    .balign 8
timer:
    .quad   0, 0, 0, 50000          // One shot after 50 ms
    .section .bss
    .balign 8
results:
    .skip   PROJECTS * 8

    .section .text
    .p2align 2
// With one path argument report keys for projects 0 through 257.
// Without arguments output page sizes followed by four sleep results.
    .global _start
    .type   _start, %function
_start:
    adr     x19, results
    mov     x20, #0
    ldr     x9, [sp]
    cmp     x9, #1
    b.eq    .Lpages
    ldr     x21, [sp, #16]
.Lkey:
    mov     x0, x21
    mov     x1, x20
    bl      ftok
    str     x0, [x19, x20, lsl #3]
    add     x20, x20, #1
    cmp     x20, #PROJECTS
    b.lo    .Lkey
    b       .Lwrite
.Lpages:
    bl      pagesize
    str     x0, [x19, x20, lsl #3]
    add     x20, x20, #1
    cmp     x20, #PAGES
    b.lo    .Lpages
    mov     x0, #-1
    bl      sleep
    str     x0, [x19, #PAGES*8]
    mov     x0, #0
    bl      sleep
    str     x0, [x19, #(PAGES+1)*8]
    mov     x0, #1
    bl      sleep
    str     x0, [x19, #(PAGES+2)*8]
    mov     w0, #SIGALRM
    adr     x1, handler
    mov     x2, #0
    bl      install_signal
    cbnz    x0, .Lbad
    mov     x0, #0                  // ITIMER_REAL for this process only
    adr     x1, timer
    mov     x2, #0
    mov     x8, #SYS_SETITIMER
    svc     #0
    cbnz    x0, .Lbad
    mov     x0, #2
    bl      sleep
    str     x0, [x19, #(PAGES+3)*8]
    add     x20, x20, #4
.Lwrite:
    mov     w0, #STDOUT
    mov     x1, x19
    lsl     x2, x20, #3
    bl      write_span
    cmp     x0, x20, lsl #3
    cset    w0, ne
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Consume SIGALRM and return through the kernel signal trampoline.
    .type   handler, %function
handler:
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",%progbits
