// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Send the CGI process working directory with its trailing NUL.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "linux/cwd.inc"
    .equ    STDERR, 2

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n"
    .equ    HEADER_LEN, .-header
memory:
    .ascii  "[cgiroot error] out of memory error\n"
    .equ    MEMORY_LEN, .-memory
path:
    .ascii  "[cgiroot error] getcwd failed\n"
    .equ    PATH_LEN, .-path
error:
    .ascii  "Error 500: Internal Server Error\n"
    .equ    ERROR_LEN, .-error

    .section .text
    .p2align 2

// Process entry without arguments. Keep status in w21 across output calls.
// Only this process owns the break. Exit 1 for allocation, path or I/O errors.
    .global _start
    .type   _start, %function
_start:
    mov     w21, #1
    mov     x0, #STDOUT
    adr     x1, header
    mov     x2, #HEADER_LEN
    bl      write_span
    tbnz    x0, #63, .Lexit
    cwd_acquire 16, .Lmemory, .Lpath
    mov     x2, x0                  // Include the historical final zero
    mov     x1, x19
    mov     x0, #STDOUT
    bl      write_span
    lsr     x21, x0, #63
    b       .Lrelease
.Lmemory:
    adr     x1, memory
    mov     x2, #MEMORY_LEN
    b       .Lreport
.Lpath:
    adr     x1, path
    mov     x2, #PATH_LEN
.Lreport:
    mov     x0, #STDERR
    bl      write_span
    mov     x0, #STDOUT
    adr     x1, error
    mov     x2, #ERROR_LEN
    bl      write_span
.Lrelease:
    cwd_release
.Lexit:
    mov     w0, w21
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
