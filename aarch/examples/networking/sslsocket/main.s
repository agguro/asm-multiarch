// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Verify a local TLS fixture and save its reply via OpenSSL BIOs.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

    .include "linux.inc"
    .include "linux/file.inc"
    .equ    SYS_UNLINKAT, 35
    .equ    SSL_VERIFY_PEER, 1
    .equ    CREATE_EXCLUSIVE, 193   // O_WRONLY | O_CREAT | O_EXCL

    .section .text
    .p2align 2
// One loopback port argument. x19 owns the context, x20 owns the BIO
// chain, x21 and w22 track writes, w23 owns the newly created file.
// Exit 1 for any reported error. Use a private fixture directory.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    cmp     x9, #2
    b.ne    .Lerror
    ldr     x0, [sp, #16]
    adr     x1, buffer
    bl      local_address
    cbnz    x0, .Lerror
    mov     x0, #0
    mov     x1, #0
    bl      OPENSSL_init_ssl
    cmp     w0, #1
    b.ne    .Lerror
    bl      TLS_client_method
    cbz     x0, .Lerror
    bl      SSL_CTX_new
    cbz     x0, .Lerror
    mov     x19, x0
    adr     x1, trust
    mov     x2, #0
    bl      SSL_CTX_load_verify_locations
    cmp     w0, #1
    b.ne    .Lctx_error
    mov     x0, x19
    mov     w1, #SSL_VERIFY_PEER
    mov     x2, #0
    bl      SSL_CTX_set_verify
    mov     x0, x19
    bl      BIO_new_ssl_connect
    cbz     x0, .Lctx_error
    mov     x20, x0
    mov     w1, #BIO_C_GET_SSL
    mov     x2, #0
    adr     x3, session
    bl      BIO_ctrl
    cmp     x0, #0
    b.le    .Lbio_error
    adr     x24, session
    ldr     x24, [x24]
    cbz     x24, .Lbio_error
    mov     x0, x24
    adr     x1, identity
    bl      SSL_set1_host
    cmp     w0, #1
    b.ne    .Lbio_error

    // Connect to numeric loopback only. Verify the name localhost.
    mov     x0, x20
    mov     w1, #BIO_C_SET_CONNECT
    mov     x2, #0
    adr     x3, host
    bl      BIO_ctrl
    cmp     x0, #0
    b.le    .Lbio_error
    mov     x0, x20
    mov     w1, #BIO_C_SET_CONNECT
    mov     x2, #1
    ldr     x3, [sp, #16]
    bl      BIO_ctrl
    cmp     x0, #0
    b.le    .Lbio_error
    mov     x0, x20
    mov     w1, #BIO_C_DO_STATE_MACHINE
    mov     x2, #0
    mov     x3, #0
    bl      BIO_ctrl
    cmp     x0, #0
    b.le    .Lbio_error
    adr     x21, request
    mov     w22, #request_len
.Lsend:
    mov     x0, x20
    mov     x1, x21
    mov     w2, w22
    bl      BIO_write
    cmp     w0, #0
    b.le    .Lbio_error
    add     x21, x21, w0, uxtw
    subs    w22, w22, w0
    b.ne    .Lsend
    mov     x0, #AT_FDCWD
    adr     x1, filename
    mov     w2, #CREATE_EXCLUSIVE
    mov     w3, #0600
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lfile_error
    mov     w23, w0
.Lread:
    mov     x0, x20
    adr     x1, buffer
    mov     w2, #1024
    bl      BIO_read
    cmp     w0, #0
    b.lt    .Ldiscard
    b.eq    .Leof
    mov     w2, w0
    mov     w0, w23
    adr     x1, buffer
    bl      write_span
    tbnz    x0, #63, .Ldiscard
    b       .Lread
.Leof:
    mov     x0, x24
    bl      SSL_get_shutdown
    tbz     w0, #1, .Ldiscard       // Require peer close_notify
    mov     x0, x24
    bl      SSL_shutdown
    mov     w0, w23
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    x0, .Lremove
    mov     w21, #0
    b       .Lfree
.Ldiscard:
    mov     w0, w23
    mov     x8, #SYS_CLOSE
    svc     #0
.Lremove:
    mov     x0, #AT_FDCWD
    adr     x1, filename
    mov     x2, #0
    mov     x8, #SYS_UNLINKAT
    svc     #0
.Lbio_error:
    mov     w21, #1
    b       .Lfree
.Lfile_error:
    mov     w21, #2
.Lfree:
    mov     x0, x20
    bl      BIO_free_all
    b       .Lctx
.Lctx_error:
    mov     w21, #1
.Lctx:
    mov     x0, x19
    bl      SSL_CTX_free
    mov     w0, #0
    cbz     w21, .Lexit
    cmp     w21, #2
    b.ne    .Lerror
    adr     x1, file_error
    mov     x2, #file_len
    b       .Lreport
.Lerror:
    adr     x1, tls_error
    mov     x2, #tls_len
.Lreport:
    mov     w0, #2
    bl      write_span
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
