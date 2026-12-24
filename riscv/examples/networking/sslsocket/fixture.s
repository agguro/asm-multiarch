# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Offline BIO test doubles for file and partial-transfer paths.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .bss
scenario:
    .skip   1

    .section .text
    .p2align 2
# Test-only handles have the sentinel value one. No socket, TLS,
# certificate processing or real OpenSSL objects exist in this probe.
    .irp    fn, OPENSSL_init_ssl, TLS_client_method, SSL_CTX_new, SSL_CTX_load_verify_locations
    .global \fn
    .type   \fn, @function
\fn:
    li      a0, 1
    ret
    .size   \fn, .-\fn
    .endr
    .irp    fn, SSL_CTX_set_verify, BIO_new_ssl_connect, SSL_set1_host, SSL_shutdown, BIO_free_all, SSL_CTX_free
    .global \fn
    .type   \fn, @function
\fn:
    li      a0, 1
    ret
    .size   \fn, .-\fn
    .endr

# The first digit of the dummy port selects the simulated outcome.
    .global BIO_ctrl
    .type   BIO_ctrl, @function
BIO_ctrl:
    li      t6, 110
    bne     a1, t6, .Lconnect
    sd      a0, 0(a3)
    ret
.Lconnect:
    li      t6, 100
    bne     a1, t6, .Lstate
    beqz    a2, .Lsuccess
    lbu     t0, 0(a3)
    lla     t1, scenario
    sb      t0, 0(t1)
    j       .Lsuccess
.Lstate:
    lla     t1, scenario
    lbu     t0, 0(t1)
    li      t6, '4'
    xor     a0, t0, t6
    snez    a0, a0
    ret
.Lsuccess:
    li      a0, 1
    ret
    .size   BIO_ctrl, .-BIO_ctrl

# Return short counts while echoing the request to the test harness.
    .global BIO_write
    .type   BIO_write, @function
BIO_write:
    li      t0, 7
    bltu    a2, t0, .Lwrite
    mv      a2, t0
.Lwrite:
    li      a0, STDOUT
    li      a7, SYS_WRITE
    ecall
    ret
    .size   BIO_write, .-BIO_write

# Supply synthetic bytes via stdin. Scenario 3 reports failure on EOF.
    .global BIO_read
    .type   BIO_read, @function
BIO_read:
    li      a0, STDIN
    li      a7, SYS_READ
    ecall
    bnez    a0, .Lreturn
    lla     t1, scenario
    lbu     t0, 0(t1)
    li      t6, '3'
    bne     t0, t6, .Lreturn
    li      a0, -1
.Lreturn:
    ret
    .size   BIO_read, .-BIO_read

# Scenario 2 omits the peer shutdown indication.
    .global SSL_get_shutdown
    .type   SSL_get_shutdown, @function
SSL_get_shutdown:
    lla     t1, scenario
    lbu     t0, 0(t1)
    li      t6, '2'
    xor     a0, t0, t6
    snez    a0, a0
    slli    a0, a0, 1
    ret
    .size   SSL_get_shutdown, .-SSL_get_shutdown

    .section .note.GNU-stack,"",@progbits
