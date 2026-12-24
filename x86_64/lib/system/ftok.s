# =============================================================================
# Project:      asm-linux-maintenance
# File:         ftok.s
# Description:  Form a System V IPC key from file metadata and a project byte.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       http://beej.us/guide/bgipc/output/html/multipage/mq.html
# =============================================================================

    .include "linux/file.inc"
    .section .text

# Function:     ftok
# Input:        rdi = NUL-terminated path, rsi = project ID (low byte used).
# Output:       rax = zero-extended 32-bit key or negative Linux errno.
# Clobbers:     rcx, r11, flags. Uses a private stat buffer and one descriptor.
    .global ftok
    .type   ftok, @function
ftok:
    .cfi_startproc
    .irp    reg, rdi, rsi, r8, r9
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    subq    $STAT_bytes, %rsp
    .cfi_adjust_cfa_offset STAT_bytes
    movl    %esi, %r8d
    # Metadata only: do not block opening a FIFO or inherit the descriptor.
    movl    $(O_PATH | O_CLOEXEC), %esi
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lreturn
    movq    %rax, %rdi
    movq    %rsp, %rsi
    movl    $SYS_fstat, %eax
    syscall
    movq    %rax, %r9                   # Retain the first failure across close
    movl    $SYS_close, %eax
    syscall
    testq   %r9, %r9
    js      .Lstat_error
    testq   %rax, %rax
    js      .Lreturn

    # Preserve the original project:device:inode layout of 8:8:16 bits.
    movzwl  STAT_ino(%rsp), %eax
    movzbl  STAT_dev(%rsp), %ecx
    shll    $16, %ecx
    orl     %ecx, %eax
    shll    $24, %r8d
    orl     %r8d, %eax
    jmp     .Lreturn
.Lstat_error:
    movq    %r9, %rax
.Lreturn:
    addq    $STAT_bytes, %rsp
    .cfi_adjust_cfa_offset -STAT_bytes
    .irp    reg, r9, r8, rsi, rdi
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   ftok, .-ftok

    .section .note.GNU-stack,"",@progbits
