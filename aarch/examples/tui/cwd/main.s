// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show the physical working directory with two buffer strategies.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "linux/cwd.inc"
    .equ    STDERR, 2
    .if     ARCHIVE
    .equ    STEP, 16
    .else
    .equ    STEP, 64
    .endif

    .section .rodata
memory_error:
    .ascii  "Error: out of memory\n"
    .equ    MEMORY_LEN, .-memory_error
path_error:
    .ascii  "Error: getcwd failed\n"
    .equ    PATH_LEN, .-path_error
newline:
    .byte   10

    .section .text
    .p2align 2

// Process entry without arguments. Keep the private break in x19 and
// exit status in w21. Every path releases the allocation. Exit 1 on error.
    .global _start
    .type   _start, %function
_start:
    mov     w21, #1
    cwd_acquire STEP, .Lmemory, .Lpath
    .if     !ARCHIVE
    mov     x0, x19
    bl      strlen                  // Exclude the kernel terminator
    .endif
    mov     x2, x0                  // Archive keeps the raw getcwd count
    mov     x1, x19
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lrelease
    mov     x0, #STDOUT
    adr     x1, newline
    mov     x2, #1
    bl      write_span
    lsr     x21, x0, #63
    b       .Lrelease
.Lmemory:
    adr     x1, memory_error
    mov     x2, #MEMORY_LEN
    b       .Lreport
.Lpath:
    adr     x1, path_error
    mov     x2, #PATH_LEN
.Lreport:
    mov     x0, #STDERR
    bl      write_span
.Lrelease:
    cwd_release
    mov     w0, w21
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
