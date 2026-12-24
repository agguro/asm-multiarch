# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Verify a local TLS fixture and save its reply via OpenSSL BIOs.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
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
request_end:
file_error:
    .ascii  "cannot create response.txt\n"
file_end:
tls_error:
    .ascii  "local TLS exchange failed\n"
tls_end:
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
    .equ    CREATE_EXCLUSIVE, 193   # O_WRONLY | O_CREAT | O_EXCL

    .section .text
    .p2align 2
# One loopback port argument. s1 owns the context, s2 owns the BIO
# chain, s3 and s4 track writes, s5 owns the newly created file.
# Exit 1 for any reported error. Use a private fixture directory.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t6, 2
    bne     t0, t6, .Lerror
    ld      a0, 16(sp)
    lla     a1, buffer
    call    local_address
    bnez    a0, .Lerror
    li      a0, 0
    li      a1, 0
    call    OPENSSL_init_ssl
    li      t6, 1
    bne     a0, t6, .Lerror
    call    TLS_client_method
    beqz    a0, .Lerror
    call    SSL_CTX_new
    beqz    a0, .Lerror
    mv      s1, a0
    lla     a1, trust
    li      a2, 0
    call    SSL_CTX_load_verify_locations
    li      t6, 1
    bne     a0, t6, .Lctx_error
    mv      a0, s1
    li      a1, SSL_VERIFY_PEER
    li      a2, 0
    call    SSL_CTX_set_verify
    mv      a0, s1
    call    BIO_new_ssl_connect
    beqz    a0, .Lctx_error
    mv      s2, a0
    li      a1, BIO_C_GET_SSL
    li      a2, 0
    lla     a3, session
    call    BIO_ctrl
    ble     a0, zero, .Lbio_error
    lla     s6, session
    ld      s6, 0(s6)
    beqz    s6, .Lbio_error
    mv      a0, s6
    lla     a1, identity
    call    SSL_set1_host
    li      t6, 1
    bne     a0, t6, .Lbio_error

# Connect to numeric loopback only. Verify the name localhost.
    mv      a0, s2
    li      a1, BIO_C_SET_CONNECT
    li      a2, 0
    lla     a3, host
    call    BIO_ctrl
    ble     a0, zero, .Lbio_error
    mv      a0, s2
    li      a1, BIO_C_SET_CONNECT
    li      a2, 1
    ld      a3, 16(sp)
    call    BIO_ctrl
    ble     a0, zero, .Lbio_error
    mv      a0, s2
    li      a1, BIO_C_DO_STATE_MACHINE
    li      a2, 0
    li      a3, 0
    call    BIO_ctrl
    ble     a0, zero, .Lbio_error
    lla     s3, request
    lla     s4, request_end
    sub     s4, s4, s3
.Lsend:
    mv      a0, s2
    mv      a1, s3
    mv      a2, s4
    call    BIO_write
    ble     a0, zero, .Lbio_error
    add     s3, s3, a0
    sub     s4, s4, a0
    bne     s4, zero, .Lsend
    li      a0, AT_FDCWD
    lla     a1, filename
    li      a2, CREATE_EXCLUSIVE
    li      a3, 0600
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lfile_error
    mv      s5, a0
.Lread:
    mv      a0, s2
    lla     a1, buffer
    li      a2, 1024
    call    BIO_read
    blt     a0, zero, .Ldiscard
    beq     a0, zero, .Leof
    mv      a2, a0
    mv      a0, s5
    lla     a1, buffer
    call    write_span
    bltz    a0, .Ldiscard
    j       .Lread
.Leof:
    mv      a0, s6
    call    SSL_get_shutdown
    andi    a0, a0, 2
    beqz    a0, .Ldiscard        # Require peer close_notify
    mv      a0, s6
    call    SSL_shutdown
    mv      a0, s5
    li      a7, SYS_CLOSE
    ecall
    bnez    a0, .Lremove
    li      s3, 0
    j       .Lfree
.Ldiscard:
    mv      a0, s5
    li      a7, SYS_CLOSE
    ecall
.Lremove:
    li      a0, AT_FDCWD
    lla     a1, filename
    li      a2, 0
    li      a7, SYS_UNLINKAT
    ecall
.Lbio_error:
    li      s3, 1
    j       .Lfree
.Lfile_error:
    li      s3, 2
.Lfree:
    mv      a0, s2
    call    BIO_free_all
    j       .Lctx
.Lctx_error:
    li      s3, 1
.Lctx:
    mv      a0, s1
    call    SSL_CTX_free
    li      a0, 0
    beqz    s3, .Lexit
    li      t6, 2
    bne     s3, t6, .Lerror
    lla     a1, file_error
    lla     a2, file_end
    sub     a2, a2, a1
    j       .Lreport
.Lerror:
    lla     a1, tls_error
    lla     a2, tls_end
    sub     a2, a2, a1
.Lreport:
    li      a0, 2
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
