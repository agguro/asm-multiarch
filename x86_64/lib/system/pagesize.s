# =============================================================================
# Project:      asm-linux-maintenance
# File:         pagesize.s
# Description:  Discover the page size by probing anonymous mapping alignment.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       https://stackoverflow.com/questions/3351940/detecting-the-memory-page-size/3351960#3351960
# =============================================================================

    .include "linux/mapping.inc"
    .equ    EINVAL, 22
    .section .text

# Function:     pagesize
# Input:        None. Requires permission to map and unmap anonymous memory.
# Output:       rax = page size in bytes or -1 on unexpected syscall failure.
# Clobbers:     rcx, r11, flags. Saves the original additional volatile registers.
    .global pagesize
    .type   pagesize, @function
pagesize:
    .cfi_startproc
    .irp    reg, r10, r9, r8, rdx, rsi, rdi
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr

    movl    $1, %edx                    # First power-of-two candidate
.Lprobe:
    leaq    (%rdx,%rdx), %rsi
    xorl    %edi, %edi
    movl    $PROT_NONE, %edx
    movl    $(MAP_PRIVATE | MAP_ANONYMOUS), %r10d
    movq    $-1, %r8
    xorl    %r9d, %r9d
    movl    $SYS_mmap, %eax
    syscall
    testq   %rax, %rax
    js      .Lfailed

    # Only a page-aligned midpoint can start a successful unmap.
    movq    %rax, %rdx
    shrq    $1, %rsi
    leaq    (%rdx,%rsi), %rdi
    movl    $SYS_munmap, %eax
    syscall
    movq    %rax, %r8
    movq    %rdx, %rdi
    testq   %rax, %rax
    jz      .Lrelease                   # Only the first half remains ours
    addq    %rsi, %rsi                  # Failure left the whole span intact
.Lrelease:
    movl    $SYS_munmap, %eax
    syscall
    testq   %rax, %rax
    jnz     .Lfailed
    movq    %rsi, %rax
    testq   %r8, %r8
    jz      .Lreturn
    cmpq    $-EINVAL, %r8
    jne     .Lfailed
    movq    %rsi, %rdx                  # Full span = next candidate
    btq     $62, %rdx
    jnc     .Lprobe
.Lfailed:
    movq    $-1, %rax
.Lreturn:
    .irp    reg, rdi, rsi, rdx, r8, r9, r10
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   pagesize, .-pagesize

    .section .note.GNU-stack,"",@progbits
