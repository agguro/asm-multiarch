# =============================================================================
# Project:      asm-linux-maintenance
# File:         stream_client.inc
# Description:  One request and a close-delimited loopback reply.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .equ    SYS_BRK, 214
    .section .rodata
.Lconnected:
    .ascii  "Connected\n"
.Lconnected_end:
.Lclosed:
    .ascii  "\nConnection closed\n"
.Lclosed_end:
.Lerror:
    .ascii  "local stream failed\n"
.Lerror_end:
    .ifndef heap_buffer
    .section .bss
.Lbuffer:
    .skip   chunk_size
    .endif

    .section .text
    .p2align 2
# Supply one port argument, request bytes and chunk_size. s1 holds
# the socket and s2 the receive buffer. Exit 1 on local failure.
# Process exit releases all descriptors and memory on the error path.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lfail
    ld      a0, 16(sp)
    call    local_connect
    bltz    a0, .Lfail
    mv      s1, a0
    .ifdef  heap_buffer
    li      a1, SOL_SOCKET
    li      a2, SO_RCVTIMEO
    lla     a3, timeout
    li      a4, 16                  # Two LP64 timeval fields
    li      a7, SYS_SETSOCKOPT
    ecall
    bnez    a0, .Lfail
    li      a0, 0
    li      a7, SYS_BRK
    ecall
    mv      s2, a0
    li      s3, chunk_size
    add     s3, a0, s3
    mv      a0, s3
    ecall
    bne     a0, s3, .Lfail
    .else
    lla     s2, .Lbuffer
    .endif
    .ifndef quiet
    li      a0, STDOUT
    lla     a1, .Lconnected
    lla     a2, .Lconnected_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfail
    .endif
    mv      a0, s1
    lla     a1, request
    lla     a2, request_end
    sub     a2, a2, a1
    call    send_request
    bnez    a0, .Lfail
.Lnext:
    mv      a0, s1
    mv      a1, s2
    li      a2, chunk_size
    li      a3, 0
    li      a4, 0
    li      a5, 0
    li      a7, SYS_RECVFROM
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lnext
    bltz    a0, .Lfail
    beqz    a0, .Ldone
    mv      a2, a0
    mv      a1, s2
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lfail
    j       .Lnext
.Ldone:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    .ifdef  heap_buffer
    mv      a0, s2
    li      a7, SYS_BRK
    ecall
    bne     a0, s2, .Lfail
    .endif
    .ifndef quiet
    li      a0, STDOUT
    lla     a1, .Lclosed
    lla     a2, .Lclosed_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfail
    .endif
    li      a0, 0
    j       .Lexit
.Lfail:
    li      a0, 2
    lla     a1, .Lerror
    lla     a2, .Lerror_end
    sub     a2, a2, a1
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
