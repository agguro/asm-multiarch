# =============================================================================
# Project:      asm-linux-maintenance
# File:         launch.inc
# Description:  Fork an archive utility with fixed arguments and no environment.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lfork:
    .ascii  "fork error\n"
    .equ    fork_len, .-.Lfork
.Lwait:
    .ascii  "wait4 error\n"
    .equ    wait_len, .-.Lwait
.Lexec:
    .ascii  "execve error\n"
    .equ    exec_len, .-.Lexec

    .section .text
    .macro  argument name
    leaq    \name(%rip), %rax
    pushq   %rax
    .endm

# Process entry. The parent returns the utility status or 128 + signal.
    .global _start
    .type   _start, @function
_start:
    movl    $57, %eax                   # fork
    syscall
    testq   %rax, %rax
    js      .Lfork_error
    jz      .Lchild
    movq    $wait_selector, %rdi        # Same process group or any child
    call    wait_child
    testq   %rax, %rax
    js      .Lwait_error
    movl    %edx, %edi
    andl    $127, %edi
    jnz     .Lsignal
    movzbl  %dh, %edi
    jmp     .Lexit
.Lsignal:
    addl    $128, %edi
    jmp     .Lexit
.Lchild:
    movq    %rsp, %rbp
    pushq   $0
    movq    %rsp, %rdx                  # envp points to a single NULL.
    build_arguments
    movq    %rsp, %rsi
    leaq    command(%rip), %rdi
    movl    $59, %eax                   # execve returns only on failure.
    syscall
    movq    %rbp, %rsp
    leaq    .Lexec(%rip), %rsi
    movl    $exec_len, %edx
    movl    $127, %ebx
    jmp     .Lerror
.Lfork_error:
    leaq    .Lfork(%rip), %rsi
    movl    $fork_len, %edx
    jmp     .Lparent_error
.Lwait_error:
    leaq    .Lwait(%rip), %rsi
    movl    $wait_len, %edx
.Lparent_error:
    movl    $1, %ebx
.Lerror:
    movl    $2, %edi
    call    write_span
    movl    %ebx, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
