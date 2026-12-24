# =============================================================================
# Project:      asm-linux-maintenance
# File:         vat_get.inc
# Description:  Stage a loopback GET response through a pipe and program break.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .data
request:
    .ascii  "GET /check/"
country:
    .ascii  "XX/"
number:
    .ascii  "0000000000/XX/0000000000 HTTP/1.1\r\n"
    .ascii  "Host: localhost\r\nAccept: application/json\r\n"
    .ascii  "Accept-Language: en-US,en;q=0.5\r\nConnection: close\r\n\r\n"
request_end:
    .section .rodata
failure:
    .ascii  "local request failed\n"
failure_end:
    .section .bss
    .balign 8
pipefds:
    .skip   8
chunk:
    .skip   100

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .equ    SYS_PIPE2, 59
    .equ    SYS_BRK, 214
    .equ    LIMIT, 1048576

    .section .text
    .p2align 2
# Take a single loopback port. The consumer prepares the request
# before connecting and emits from s2 (start) and s3 (length).
# Exit releases both pipe ends. Any local error returns status one.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lfailure
    prepare
    lla     s4, pipefds
    mv      a0, s4
    li      a1, 0
    li      a7, SYS_PIPE2
    ecall
    bnez    a0, .Lfailure
    ld      a0, 16(sp)
    call    local_connect
    bltz    a0, .Lfailure
    mv      s1, a0
    lla     a1, request
    lla     a2, request_end
    sub     a2, a2, a1
    call    send_request
    bnez    a0, .Lfailure
    li      a0, 0
    li      a7, SYS_BRK
    ecall
    mv      s2, a0
    li      s3, LIMIT
    add     s3, a0, s3
    mv      a0, s3
    ecall
    bne     a0, s3, .Lfailure
    li      s3, 0
    lla     s5, chunk
.Lreceive:
    mv      a0, s1
    mv      a1, s5
    li      a2, 100
    li      a3, 0
    li      a4, 0
    li      a5, 0
    li      a7, SYS_RECVFROM
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lreceive
    bltz    a0, .Lfailure
    beqz    a0, .Lcomplete
    mv      s6, a0
    add     t0, s3, s6
    li      t6, LIMIT
    bgtu    t0, t6, .Lfailure

# Drain every chunk immediately so the single writer never
# needs to wait for itself to free space in the pipe.
    mv      a2, s6
    mv      a1, s5
    lw      a0, 4(s4)
    call    write_span
    bltz    a0, .Lfailure
    lw      a0, 0(s4)
    mv      a1, s5
    mv      a2, s6
    call    read_exact
    bnez    a0, .Lfailure
    li      t0, 0
.Lcopy:
    add     t2, s5, t0
    lbu     t1, 0(t2)
    add     t2, s2, s3
    sb      t1, 0(t2)
    addi    s3, s3, 1
    addi    t0, t0, 1
    bltu    t0, s6, .Lcopy
    j       .Lreceive
.Lcomplete:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    emit
    mv      a0, s2
    li      a7, SYS_BRK
    ecall
    bne     a0, s2, .Lfailure
    li      a0, 0
    j       .Lexit
.Lfailure:
    li      a0, 2
    lla     a1, failure
    lla     a2, failure_end
    sub     a2, a2, a1
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
