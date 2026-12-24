# =============================================================================
# Project:      asm-linux-maintenance
# File:         start_main.s
# Description:  Enter an assembly main function from the Linux initial stack.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .text

# Function:     _start
# Input:        Initial process stack containing argc, argv, NULL, envp, NULL.
# Output:       Call main(argc, argv, envp), exit with its integer status.
# Clobbers:     Process state. No CRT initialization, cleanup or return.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    xorl    %ebp, %ebp
    movq    (%rsp), %rdi
    leaq    8(%rsp), %rsi
    leaq    8(%rsi,%rdi,8), %rdx         # Skip all argv pointers and the NULL
    call    main                         # Entry rsp is already 16-byte aligned
    movl    %eax, %edi
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
