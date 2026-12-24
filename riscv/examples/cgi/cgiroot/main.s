# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Send the CGI process working directory with its trailing NUL.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "linux/cwd.inc"
    .equ    STDERR, 2

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n"
header_end:
memory:
    .ascii  "[cgiroot error] out of memory error\n"
memory_end:
path:
    .ascii  "[cgiroot error] getcwd failed\n"
path_end:
error:
    .ascii  "Error 500: Internal Server Error\n"
error_end:

    .section .text
    .p2align 2

# Process entry without arguments. Keep status in s3 across output calls.
# Only this process owns the break. Exit 1 for allocation, path or I/O errors.
    .global _start
    .type   _start, @function
_start:
    li      s3, 1
    li      a0, STDOUT
    lla     a1, header
    lla     a2, header_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lexit
    cwd_acquire 16, .Lmemory, .Lpath
    mv      a2, a0                  # Include the historical final zero
    mv      a1, s1
    li      a0, STDOUT
    call    write_span
    srli    s3, a0, 63
    j       .Lrelease
.Lmemory:
    lla     a1, memory
    lla     a2, memory_end
    sub     a2, a2, a1
    j       .Lreport
.Lpath:
    lla     a1, path
    lla     a2, path_end
    sub     a2, a2, a1
.Lreport:
    li      a0, STDERR
    call    write_span
    li      a0, STDOUT
    lla     a1, error
    lla     a2, error_end
    sub     a2, a2, a1
    call    write_span
.Lrelease:
    cwd_release
.Lexit:
    mv      a0, s3
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
