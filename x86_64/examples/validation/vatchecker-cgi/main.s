# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Convert a synthetic CGI form to a local VAT fixture request.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
prefix:
    .ascii  "countrycode=XX&number="
    .equ    prefix_len, .-prefix
reply:
    .ascii  "Content-Type: application/json\r\n\r\n"
    .equ    reply_len, .-reply

# Read exactly the form layout posted by the example. Only the reserved
# fixture country XX is accepted. Copy ten checked digits into the path.
    .macro  prepare
    leaq    32(%rsp), %rdi              # argc = 2, then argv[0..1] and NULL
    movl    $prefix_len+10, %esi
    movl    $1, %edx
    call    cgi_read_post
    testl   %eax, %eax
    jne     .Lfailure
    cmpq    $prefix_len+10, %rdx
    jne     .Lfailure
    movq    %rsi, %rbx
    leaq    prefix(%rip), %rdi
    movl    $prefix_len, %ecx
    repe cmpsb
    jne     .Lfailure
    leaq    number(%rip), %rdi
    movl    $10, %ecx
.Ldigit:
    lodsb
    cmpb    $48, %al
    jb      .Lfailure
    cmpb    $57, %al
    ja      .Lfailure
    stosb
    loop    .Ldigit
    movq    %rbx, %rdi
    movl    $12, %eax                   # Return POST storage before the GET.
    syscall
    .endm

# r13 points to r14 bytes. Find the actual CRLF separator instead of assuming
# that every fixture supplies a 183-byte header.
    .macro  emit
    movq    %r13, %rbx
.Lscan:
    cmpq    $4, %r14
    jb      .Lfailure
    cmpl    $0x0a0d0a0d, (%rbx)
    je      .Lbody
    incq    %rbx
    decq    %r14
    jmp     .Lscan
.Lbody:
    movl    $1, %edi
    leaq    reply(%rip), %rsi
    movl    $reply_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    movl    $1, %edi
    leaq    4(%rbx), %rsi
    leaq    -4(%r14), %rdx
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    .endm
    .include "../vat_get.inc"
