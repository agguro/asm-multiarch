# =============================================================================
# Project:      asm-linux-maintenance
# File:         post.s
# Description:  Read an exact CGI body into process-owned program-break storage.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_brk, 12
    .equ    SYS_read, 0
    .equ    EINTR, 4

    .section .rodata
method_key:
    .ascii  "REQUEST_METHOD="
    .equ    method_size, .-method_key
length_key:
    .ascii  "CONTENT_LENGTH="
    .equ    length_size, .-length_key
post:
    .asciz  "POST"

    .section .text

# Function:     cgi_read_post
# Input:        rdi = envp, esi = byte limit, edx = 1 to require POST, else 0.
# Output:       eax = 0 success, 1 wrong method, 2 too large, 3 other error.
#               Success returns rsi = original break, rdx = body length and
#               r8 = length text. Four writable zero bytes follow the body.
#               Caller must own brk exclusively and restore it after use.
# Clobbers:     SysV caller-saved registers and flags.
    .global cgi_read_post
    .type   cgi_read_post, @function
cgi_read_post:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    movq    %rdi, %r12
    movl    %esi, %r13d
    testl   %edx, %edx
    jz      .Lsize
    leaq    method_key(%rip), %rsi
    movl    $method_size, %edx
    call    cgi_lookup
    testq   %rax, %rax
    jz      .Lskip
    movq    %rax, %rsi
    leaq    post(%rip), %rdi
    movl    $5, %ecx
    repe cmpsb
    jne     .Lskip
.Lsize:
    movq    %r12, %rdi
    leaq    length_key(%rip), %rsi
    movl    $length_size, %edx
    call    cgi_lookup
    testq   %rax, %rax
    jz      .Lbad
    movq    %rax, %r8
    movq    %rax, %rsi
    cmpb    $0, (%rsi)
    je      .Lbad
    xorl    %ebx, %ebx
.Ldigit:
    lodsb
    testb   %al, %al
    jz      .Lreserve
    subb    $'0', %al
    cmpb    $9, %al
    ja      .Lbad
    movzbl  %al, %eax
    imulq   $10, %rbx, %rbx             # Prior value <= unsigned 32-bit limit
    addq    %rax, %rbx
    cmpq    %r13, %rbx
    ja      .Llarge
    jmp     .Ldigit
.Lreserve:
    xorl    %edi, %edi
    movl    $SYS_brk, %eax
    syscall
    movq    %rax, %r12
    leaq    4(%rax,%rbx), %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %rdi, %rax
    jne     .Lbad
    movq    %r12, %rsi
    movq    %rbx, %rdx
.Lread:
    testq   %rdx, %rdx
    jz      .Lready
    xorl    %edi, %edi
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    jle     .Lshort
    addq    %rax, %rsi
    subq    %rax, %rdx
    jmp     .Lread
.Lready:
    movl    $0, (%rsi)
    movq    %r12, %rsi
    movq    %rbx, %rdx
    xorl    %eax, %eax
    jmp     .Ldone
.Lshort:
    movq    %r12, %rdi
    movl    $SYS_brk, %eax
    syscall
.Lbad:
    movl    $3, %eax
    jmp     .Ldone
.Lskip:
    movl    $1, %eax
    jmp     .Ldone
.Llarge:
    movl    $2, %eax
.Ldone:
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   cgi_read_post, .-cgi_read_post

    .section .note.GNU-stack,"",@progbits
