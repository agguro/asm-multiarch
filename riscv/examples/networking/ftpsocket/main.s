# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate a fixed FTP control dialogue with a local fixture.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
connected:
    .ascii  "Connected\n"
connected_end:
closed:
    .ascii  "Connection closed\n"
closed_end:
failure:
    .ascii  "local dialogue failed\n"
failure_end:

# Length-prefixed commands share the same receive and display path.
    .macro  command line
    .byte   2f-1f
1:
    .ascii  "\line\r\n"
2:
    .endm
commands:
    command "CWD fixture"
    command "USER fixture"
    command "PASS synthetic"
    command "SYST"
    command "PASV"
    command "PWD"
    command "CWD fixture"
    command "PWD"
    command "QUIT"
    .byte   0
    .section .bss
buffer:
    .skip   256

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .section .text
    .p2align 2
# Take one loopback port. Display each complete reply before sending
# the next fixed control line. Never initiate a data connection.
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
    lla     s2, commands
    lla     s3, buffer
    li      a0, STDOUT
    lla     a1, connected
    lla     a2, connected_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfail

# The greeting comes first. Read one byte at a time to avoid
# consuming the start of another line in a fragmented stream.
.Lreply:
    li      s4, 0
.Lmore:
    mv      a0, s1
    add     a1, s3, s4
    li      a2, 1
    li      a3, 0
    li      a4, 0
    li      a5, 0
    li      a7, SYS_RECVFROM
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lmore
    li      t6, 1
    bne     a0, t6, .Lfail
    add     t0, s3, s4
    lbu     t0, 0(t0)
    addi    s4, s4, 1
    li      t6, 10
    beq     t0, t6, .Lline
    li      t6, 256
    bltu    s4, t6, .Lmore
    j       .Lfail
.Lline:
    li      a0, STDOUT
    mv      a1, s3
    mv      a2, s4
    call    write_span
    bltz    a0, .Lfail
    lbu     a2, 0(s2)
    addi    s2, s2, 1
    beqz    a2, .Ldone
    mv      a0, s1
    mv      a1, s2
    add     s2, s2, a2
    call    send_request
    beqz    a0, .Lreply
    j       .Lfail
.Ldone:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    li      a0, STDOUT
    lla     a1, closed
    lla     a2, closed_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfail
    li      a0, 0
    j       .Lexit
.Lfail:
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
