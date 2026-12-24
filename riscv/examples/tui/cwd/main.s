# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show the physical working directory with two buffer strategies.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
memory_error_end:
path_error:
    .ascii  "Error: getcwd failed\n"
path_error_end:
newline:
    .byte   10

    .section .text
    .p2align 2

# Process entry without arguments. Keep the private break in s1 and
# exit status in s3. Every path releases the allocation. Exit 1 on error.
    .global _start
    .type   _start, @function
_start:
    li      s3, 1
    cwd_acquire STEP, .Lmemory, .Lpath
    .if     !ARCHIVE
    mv      a0, s1
    call    strlen                  # Exclude the kernel terminator
    .endif
    mv      a2, a0                  # Archive keeps the raw getcwd count
    mv      a1, s1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lrelease
    li      a0, STDOUT
    lla     a1, newline
    li      a2, 1
    call    write_span
    srli    s3, a0, 63
    j       .Lrelease
.Lmemory:
    lla     a1, memory_error
    lla     a2, memory_error_end
    sub     a2, a2, a1
    j       .Lreport
.Lpath:
    lla     a1, path_error
    lla     a2, path_error_end
    sub     a2, a2, a1
.Lreport:
    li      a0, STDERR
    call    write_span
.Lrelease:
    cwd_release
    mv      a0, s3
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
