# =============================================================================
# Project:      asm-linux-maintenance
# File:         wait_child.s
# Description:  Reap a child and return its Linux wait status.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_wait4, 61
    .equ    EINTR, 4

    .section .text

# Function:     wait_child
# Input:        rdi = PID, 0 for current process group, -1 for any child.
# Output:       rax = PID or negative errno, edx = raw status on success.
# Clobbers:     rax, rcx, rdx, rsi, r10, r11, flags.
    .global wait_child
    .type   wait_child, @function
wait_child:
    subq    $8, %rsp
    movq    %rsp, %rsi
    xorl    %r10d, %r10d                # No resource usage record
.Lretry:
    xorl    %edx, %edx
    movl    $SYS_wait4, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lretry
    movl    (%rsp), %edx
    addq    $8, %rsp
    ret
    .size   wait_child, .-wait_child

    .section .note.GNU-stack,"",@progbits
