# =============================================================================
# Project:      asm-linux-maintenance
# File:         demo.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Display one automatic and one explicit seed sample.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     chaos_run
# Input:        None. Requires SSE4.1.
# Output:       Two lines on stdout. eax = 0 on success or 1 on write error.
# Clobbers:     SysV caller-saved registers and flags.
    .global chaos_run
    .type   chaos_run, @function
chaos_run:
    pushq   %rbx
    subq    $32, %rsp
    xorl    %ebx, %ebx
    xorl    %edi, %edi
.Lsample:
    call    init_entropy@PLT
    call    get_random_number@PLT
    movq    %rax, %rdi
    call    qwordbin2hexascii@PLT
    movq    %rax, (%rsp)                # Display-order variant, high digits first
    movq    %rdx, 8(%rsp)
    movb    $10, 16(%rsp)
    movl    $1, %edi
    movq    %rsp, %rsi
    movl    $17, %edx
    call    write_span@PLT
    testq   %rax, %rax
    js      .Lfailed
    movabsq $0x1234567890abcdef, %rdi
    incl    %ebx
    cmpl    $2, %ebx
    jb      .Lsample
    xorl    %eax, %eax
    jmp     .Lreturn
.Lfailed:
    movl    $1, %eax
.Lreturn:
    addq    $32, %rsp
    popq    %rbx
    ret
    .size   chaos_run, .-chaos_run

    .section .note.GNU-stack,"",@progbits
