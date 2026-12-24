# =============================================================================
# Project:      asm-linux-maintenance
# File:         libhello.s
# Source:       x86_64/examples/tui/basics/static-library/libhello.asm
# Description:  Two raw Linux syscall wrappers for the archive example.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_write, 1
    .equ    SYS_exit, 60
    .equ    STDOUT_FILENO, 1
    .section .text

# Function:     WriteString
# Input:        rsi = readable bytes, rdx = byte count.
# Output:       rax = result of one write to stdout, including negative errno.
# Clobbers:     rax, rdi, rcx, r11 and flags.
    .global WriteString
    .type   WriteString, @function
WriteString:
    movl    $STDOUT_FILENO, %edi
    movl    $SYS_write, %eax
    syscall
    ret
    .size   WriteString, .-WriteString

# Function:     Exit
# Input:        None. The example uses a fixed successful exit status.
# Output:       Terminate the calling Linux thread with status zero.
# Clobbers:     No return.
    .global Exit
    .type   Exit, @function
Exit:
    xorl    %edi, %edi
    movl    $SYS_exit, %eax
    syscall
    .size   Exit, .-Exit

    .section .note.GNU-stack,"",@progbits
