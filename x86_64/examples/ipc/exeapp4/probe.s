# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check two synthetic environment entries and report argv.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
display:
    .asciz  "DISPLAY=:0"
    .equ    display_len, .-display
search:
    .asciz  "PATH=/usr/bin"
    .equ    search_len, .-search

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lbad
    movq    32(%rsp), %rsi
    testq   %rsi, %rsi
    jz      .Lbad
    leaq    display(%rip), %rdi
    movl    $display_len, %ecx
    repe cmpsb
    jne     .Lbad
    movq    40(%rsp), %rsi
    testq   %rsi, %rsi
    jz      .Lbad
    leaq    search(%rip), %rdi
    movl    $search_len, %ecx
    repe cmpsb
    jne     .Lbad
    cmpq    $0, 48(%rsp)
    jne     .Lbad
    movl    $1, %ebx
.Larg:
    movq    (%rsp,%rbx,8), %rdi
    movq    %rdi, %rsi
    movq    $-1, %rcx
    xorl    %eax, %eax
    repne scasb
    movq    %rdi, %rdx
    subq    %rsi, %rdx                  # Include NUL to show argument boundaries
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    incl    %ebx
    cmpl    $3, %ebx
    jb      .Larg
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
