# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Read one fixed PNG completely before sending CGI headers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "linux/file.inc"
    .equ    SYS_BRK, 214
    .equ    STDERR, 2

    .section .bss
    .balign 8
metadata:
    .skip   STAT_BYTES

    .macro  filename
    .ifdef  SUBDIRECTORY
    .ascii  "downloads/"
    .endif
    .ascii  "logo.png"
    .endm

    .section .rodata
path:
    filename
    .byte   0
header:
    .ascii  "Content-type: application/octet-stream\n"
    .ascii  "Content-Disposition: attachment; filename=\"logo.png\"\n\n"
header_end:
missing:
    .ascii  "Content-type: text/html\n\n<span>the file was not found</span>\n"
missing_end:
diagnostic:
    .ascii  "[downloadfile] $[CGIROOT]/"
    filename
    .ascii  " not found error\n"
diagnostic_end:
memory:
    .ascii  "[downloadfile error] out of memory error\n"
memory_end:
failed:
    .ascii  "Content-type: text/html\n\nError 500: Internal Server Error\n"
failed_end:
read_error:
    .ascii  "[downloadfile error] incomplete file\n"
read_error_end:

    .macro  send label, descriptor
    li      a0, \descriptor
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    call    write_span
    .endm

    .section .text
    .p2align 2

# Process entry, no arguments. s1 holds the descriptor, s2 the size,
# s3 the original private break and s4 the exit status. Only a complete
# read and successful output return zero. Caller controls the working directory.
    .global _start
    .type   _start, @function
_start:
    li      s4, 1
    li      a0, AT_FDCWD
    lla     a1, path
    li      a2, O_NOFOLLOW|O_NONBLOCK|O_CLOEXEC
    mv      a3, zero
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lmissing
    mv      s1, a0
    lla     a1, metadata
    li      a7, SYS_FSTAT
    ecall
    bnez    a0, .Lreject
    lw      a2, STAT_MODE(a1)
    li      t0, S_IFMT
    and     a2, a2, t0
    li      a3, S_IFREG
    bne     a2, a3, .Lreject
    ld      s2, STAT_SIZE(a1)
    bltz    s2, .Lreject

    mv      a0, zero
    li      a7, SYS_BRK
    ecall
    mv      s3, a0
    add     a3, s3, s2
    bltu    a3, s3, .Lmemory
    mv      a0, a3
    li      a7, SYS_BRK
    ecall
    bne     a0, a3, .Lmemory
    mv      a1, s3
    mv      a2, s2
.Lread:
    beqz    a2, .Lcomplete
    mv      a0, s1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    ble     a0, zero, .Lshort       # Never send an uninitialized suffix
    add     a1, a1, a0
    sub     a2, a2, a0
    j       .Lread
.Lcomplete:
    call    .Lclose
    bnez    a0, .Lincomplete
    send    header, STDOUT
    bltz    a0, .Lrelease
    li      a0, STDOUT
    mv      a1, s3
    mv      a2, s2
    call    write_span
    srli    s4, a0, 63
    j       .Lrelease
.Lshort:
    call    .Lclose
.Lincomplete:
    send    read_error, STDERR
    send    failed, STDOUT
.Lrelease:
    mv      a0, s3
    li      a7, SYS_BRK
    ecall
    beq     a0, s3, .Lexit
    li      s4, 1
    j       .Lexit
.Lmemory:
    call    .Lclose
    send    memory, STDERR
    send    failed, STDOUT
    j       .Lrelease
.Lreject:
    call    .Lclose
.Lmissing:
    send    diagnostic, STDERR
    send    missing, STDOUT
.Lexit:
    mv      a0, s4
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Private close of s1. Return Linux status in a0 and clobber a7.
    .type   .Lclose, @function
.Lclose:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    ret
    .size   .Lclose, .-.Lclose

    .section .note.GNU-stack,"",@progbits
