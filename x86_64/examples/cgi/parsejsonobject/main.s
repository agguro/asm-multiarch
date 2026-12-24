# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Convert a POSTed form into a JSON object of string fields.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_brk, 12
    .equ    SYS_exit, 60
    .equ    max_body, 1048576

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n{"
    .equ    header_len, .-header
hex:
    .ascii  "0123456789ABCDEF"

    .section .bss
response:
    .skip   6*max_body+header_len+3     # Longest escape is six ASCII bytes

    .section .text
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %rdi
    movl    $max_body, %esi
    movl    $1, %edx
    call    cgi_read_post
    cmpl    $1, %eax
    je      .Lok                        # Historical non-POST path is silent
    testl   %eax, %eax
    jnz     .Lbad
    movq    %rsi, %r12
    leaq    (%rsi,%rdx), %r13
    leaq    response(%rip), %rdi
    leaq    header(%rip), %rsi
    movl    $header_len, %ecx
    rep movsb
    movq    %r12, %rsi
    cmpq    %r13, %rsi
    je      .Lclose
    leaq    hex(%rip), %r9
    movb    $'"', %al
    stosb
    xorl    %r8d, %r8d                  # Zero in a name, one in a value
.Lnext:
    lodsb
    cmpb    $'&', %al
    je      .Lseparator
    cmpb    $'=', %al
    jne     .Lspace
    testl   %r8d, %r8d
    jnz     .Lemit                      # Only the first '=' splits a pair
    incl    %r8d
    movb    $':', %al
    jmp     .Ldelimiter
.Lseparator:
    testl   %r8d, %r8d
    jz      .Lbad
    xorl    %r8d, %r8d
    movb    $',', %al
.Ldelimiter:
    movb    $'"', (%rdi)
    movb    %al, 1(%rdi)
    movb    $'"', 2(%rdi)
    addq    $3, %rdi
    jmp     .Lmore
.Lspace:
    cmpb    $'+', %al
    jne     .Lescape
    movb    $' ', %al
.Lescape:
    cmpb    $'"', %al
    je      .Lquote
    cmpb    $92, %al
    je      .Lquote
    cmpb    $32, %al
    jb      .Lunicode
    cmpb    $127, %al
    jae     .Lunicode
    cmpb    $'<', %al                   # Avoid tags in the text/html response
    je      .Lunicode
    cmpb    $'>', %al
    jne     .Lemit
.Lunicode:
    movl    $0x3030755c, (%rdi)         # JSON escape prefix backslash-u00
    addq    $4, %rdi
    movzbl  %al, %edx
    shrl    $4, %edx
    movb    (%r9,%rdx), %dl
    movb    %dl, (%rdi)
    incq    %rdi
    andl    $15, %eax
    movb    (%r9,%rax), %al
    jmp     .Lemit
.Lquote:
    movb    $92, (%rdi)
    incq    %rdi
.Lemit:
    stosb
.Lmore:
    cmpq    %r13, %rsi
    jb      .Lnext
    testl   %r8d, %r8d
    jz      .Lbad
    movb    $'"', %al
    stosb
.Lclose:
    movb    $'}', %al
    stosb
    leaq    response(%rip), %rsi
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    movq    %r12, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %r12, %rax
    jne     .Lbad
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
