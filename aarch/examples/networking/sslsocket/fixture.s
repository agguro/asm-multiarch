// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Offline BIO test doubles for file and partial-transfer paths.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .bss
scenario:
    .skip   1

    .section .text
    .p2align 2
// Test-only handles have the sentinel value one. No socket, TLS,
// certificate processing or real OpenSSL objects exist in this probe.
    .irp    fn, OPENSSL_init_ssl, TLS_client_method, SSL_CTX_new, SSL_CTX_load_verify_locations
    .global \fn
    .type   \fn, %function
\fn:
    mov     x0, #1
    ret
    .size   \fn, .-\fn
    .endr
    .irp    fn, SSL_CTX_set_verify, BIO_new_ssl_connect, SSL_set1_host, SSL_shutdown, BIO_free_all, SSL_CTX_free
    .global \fn
    .type   \fn, %function
\fn:
    mov     x0, #1
    ret
    .size   \fn, .-\fn
    .endr

// The first digit of the dummy port selects the simulated outcome.
    .global BIO_ctrl
    .type   BIO_ctrl, %function
BIO_ctrl:
    cmp     w1, #110
    b.ne    .Lconnect
    str     x0, [x3]
    ret
.Lconnect:
    cmp     w1, #100
    b.ne    .Lstate
    cbz     x2, .Lsuccess
    ldrb    w9, [x3]
    adr     x10, scenario
    strb    w9, [x10]
    b       .Lsuccess
.Lstate:
    adr     x10, scenario
    ldrb    w9, [x10]
    cmp     w9, #'4'
    cset    x0, ne
    ret
.Lsuccess:
    mov     x0, #1
    ret
    .size   BIO_ctrl, .-BIO_ctrl

// Return short counts while echoing the request to the test harness.
    .global BIO_write
    .type   BIO_write, %function
BIO_write:
    mov     x9, #7
    cmp     w2, w9
    csel    w2, w2, w9, lo
    mov     w0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    ret
    .size   BIO_write, .-BIO_write

// Supply synthetic bytes via stdin. Scenario 3 reports failure on EOF.
    .global BIO_read
    .type   BIO_read, %function
BIO_read:
    mov     w0, #STDIN
    mov     x8, #SYS_READ
    svc     #0
    cbnz    x0, .Lreturn
    adr     x10, scenario
    ldrb    w9, [x10]
    cmp     w9, #'3'
    csetm   w0, eq
.Lreturn:
    ret
    .size   BIO_read, .-BIO_read

// Scenario 2 omits the peer shutdown indication.
    .global SSL_get_shutdown
    .type   SSL_get_shutdown, %function
SSL_get_shutdown:
    adr     x10, scenario
    ldrb    w9, [x10]
    cmp     w9, #'2'
    cset    w0, ne
    lsl     w0, w0, #1
    ret
    .size   SSL_get_shutdown, .-SSL_get_shutdown

    .section .note.GNU-stack,"",%progbits
