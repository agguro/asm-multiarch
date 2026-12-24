# =============================================================================
# Project:      asm-linux-maintenance
# File:         page.inc
# Description:  Prepare one page for a fixed demonstration in the current process.
# Architecture: x86_64 | Linux process entry | AT&T Syntax
# =============================================================================

    .section .bss
    .balign 4096
page:
    .skip   4096

    .section .text
    .macro  copy_text
    leaq    example(%rip), %rsi
    leaq    page(%rip), %rdi
    movl    $example_len, %ecx
    cld
    rep movsb
    .endm
    .macro  seal
    movl    $10, %eax                   # mprotect after all writes are complete
    leaq    page(%rip), %rdi
    movl    $4096, %esi
    movl    $5, %edx                    # PROT_READ | PROT_EXEC
    syscall
    testq   %rax, %rax
    js      .Lfail
    .endm
    .macro  finish
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $1, %eax
    movl    $1, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
    syscall
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .endm
