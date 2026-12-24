# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Verify a local TLS fixture and save its reply via OpenSSL BIOs.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    BIO_C_SET_CONNECT, 100
    .equ    BIO_C_DO_STATE_MACHINE, 101
    .equ    BIO_C_GET_SSL, 110
    .section .rodata
host:
    .asciz  "127.0.0.1"
identity:
    .asciz  "localhost"
trust:
    .asciz  "fixture.pem"
filename:
    .asciz  "response.txt"
request:
    .ascii  "GET / HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n"
    .equ    request_len, .-request
file_error:
    .ascii  "cannot create response.txt\n"
    .equ    file_len, .-file_error
tls_error:
    .ascii  "local TLS exchange failed\n"
    .equ    tls_len, .-tls_error
    .section .bss
    .balign 8
session:
    .skip   8
buffer:
    .skip   1024

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lerror
    movq    16(%rsp), %rdi
    leaq    buffer(%rip), %rsi
    call    local_address               # Validate port before passing it to BIO.
    testl   %eax, %eax
    jne     .Lerror
    xorl    %edi, %edi
    xorl    %esi, %esi
    call    OPENSSL_init_ssl@PLT
    cmpl    $1, %eax
    jne     .Lerror
    call    TLS_client_method@PLT
    movq    %rax, %rdi
    call    SSL_CTX_new@PLT
    testq   %rax, %rax
    jz      .Lerror
    movq    %rax, %r12
    movq    %rax, %rdi
    leaq    trust(%rip), %rsi
    xorl    %edx, %edx
    call    SSL_CTX_load_verify_locations@PLT
    cmpl    $1, %eax
    jne     .Lctx_error
    movq    %r12, %rdi
    movl    $1, %esi                    # SSL_VERIFY_PEER
    xorl    %edx, %edx
    call    SSL_CTX_set_verify@PLT
    movq    %r12, %rdi
    call    BIO_new_ssl_connect@PLT
    testq   %rax, %rax
    jz      .Lctx_error
    movq    %rax, %r13
    movq    %rax, %rdi
    movl    $BIO_C_GET_SSL, %esi
    xorl    %edx, %edx
    leaq    session(%rip), %rcx
    call    BIO_ctrl@PLT
    testq   %rax, %rax
    jle     .Lbio_error
    movq    session(%rip), %rdi
    leaq    identity(%rip), %rsi
    call    SSL_set1_host@PLT
    cmpl    $1, %eax
    jne     .Lbio_error

# Use a numeric address, a separate port and the fixture's DNS identity.
    movq    %r13, %rdi
    movl    $BIO_C_SET_CONNECT, %esi
    xorl    %edx, %edx
    leaq    host(%rip), %rcx
    call    BIO_ctrl@PLT
    testq   %rax, %rax
    jle     .Lbio_error
    movq    %r13, %rdi
    movl    $BIO_C_SET_CONNECT, %esi
    movl    $1, %edx
    movq    16(%rsp), %rcx
    call    BIO_ctrl@PLT
    testq   %rax, %rax
    jle     .Lbio_error
    movq    %r13, %rdi
    movl    $BIO_C_DO_STATE_MACHINE, %esi
    xorl    %edx, %edx
    xorl    %ecx, %ecx
    call    BIO_ctrl@PLT
    testq   %rax, %rax
    jle     .Lbio_error
    leaq    request(%rip), %r14
    movl    $request_len, %r15d
.Lsend:
    movq    %r13, %rdi
    movq    %r14, %rsi
    movl    %r15d, %edx
    call    BIO_write@PLT
    testl   %eax, %eax
    jle     .Lbio_error
    addq    %rax, %r14
    subl    %eax, %r15d
    jnz     .Lsend

    movl    $2, %eax                    # open with O_WRONLY | O_CREAT | O_EXCL
    leaq    filename(%rip), %rdi
    movl    $193, %esi
    movl    $0600, %edx
    syscall
    testq   %rax, %rax
    js      .Lfile_error
    movl    %eax, %ebx
.Lread:
    movq    %r13, %rdi
    leaq    buffer(%rip), %rsi
    movl    $1024, %edx
    call    BIO_read@PLT
    testl   %eax, %eax
    js      .Ldiscard
    jz      .Leof
    movl    %eax, %edx
    movl    %ebx, %edi
    leaq    buffer(%rip), %rsi
    call    write_span
    testq   %rax, %rax
    js      .Ldiscard
    jmp     .Lread
.Leof:
    movq    session(%rip), %rdi
    call    SSL_get_shutdown@PLT
    testl   $2, %eax                    # Require peer close_notify.
    jz      .Ldiscard
    movq    session(%rip), %rdi
    call    SSL_shutdown@PLT
    movl    $3, %eax
    movl    %ebx, %edi
    syscall
    testq   %rax, %rax
    js      .Lremove
    xorl    %r14d, %r14d
    jmp     .Lfree
.Ldiscard:
    movl    $3, %eax
    movl    %ebx, %edi
    syscall
.Lremove:
    movl    $87, %eax                   # Only the file just created here.
    leaq    filename(%rip), %rdi
    syscall
.Lbio_error:
    movl    $1, %r14d
    jmp     .Lfree
.Lfile_error:
    movl    $2, %r14d
.Lfree:
    movq    %r13, %rdi
    call    BIO_free_all@PLT
    jmp     .Lctx
.Lctx_error:
    movl    $1, %r14d
.Lctx:
    movq    %r12, %rdi
    call    SSL_CTX_free@PLT
    xorl    %edi, %edi
    testl   %r14d, %r14d
    jz      .Lexit
    cmpl    $2, %r14d
    jne     .Lerror
    leaq    file_error(%rip), %rsi
    movl    $file_len, %edx
    jmp     .Lreport
.Lerror:
    leaq    tls_error(%rip), %rsi
    movl    $tls_len, %edx
.Lreport:
    movl    $2, %edi
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
