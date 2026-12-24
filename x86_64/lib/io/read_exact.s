# =============================================================================
# Project:      asm-linux-maintenance
# File:         read_exact.s
# Description:  Fill a fixed-size record from a Linux descriptor.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_read, 0
    .equ    EINTR, 4

    .section .text

# Function:     read_exact
# Input:        edi = descriptor, rsi = destination, rdx = byte count.
# Output:       rax = 0 on success, 1 on early EOF, negative errno on failure.
#               rsi and rdx describe the unfilled suffix on return.
# Clobbers:     rax, rcx, rsi, rdx, r11, flags.
    .global read_exact
    .type   read_exact, @function
read_exact:
    testq   %rdx, %rdx
    jz      .Lok
.Lread:
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lreturn
    jz      .Leof
    addq    %rax, %rsi
    subq    %rax, %rdx
    jnz     .Lread
.Lok:
    xorl    %eax, %eax
.Lreturn:
    ret
.Leof:
    movl    $1, %eax
    ret
    .size   read_exact, .-read_exact

    .section .note.GNU-stack,"",@progbits
