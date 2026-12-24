# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Callable assembly main for the greeting example.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lmessage:
    .ascii  "Hello world from main\n"
    .equ    LENGTH, .-.Lmessage

    .section .text

# Function:     main
# Input:        argc, argv and envp unused.
# Output:       eax = zero after writing the message or one on error.
# Clobbers:     SysV volatile registers and flags. Calls print.
    .global main
    .type   main, @function
main:
    .cfi_startproc
    pushq   %rbp
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbp, -16
    movq    %rsp, %rbp                   # Retain the archive's explicit frame
    .cfi_def_cfa_register %rbp
    leaq    .Lmessage(%rip), %rdi
    movl    $LENGTH, %esi
    call    print
    cmpq    $LENGTH, %rax
    setne   %al
    movzbl  %al, %eax
    popq    %rbp
    .cfi_def_cfa %rsp, 8
    .cfi_restore %rbp
    ret
    .cfi_endproc
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
