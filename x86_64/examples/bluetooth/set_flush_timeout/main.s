# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Model an ACL handle lookup and flush timeout completion.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../io.inc"
    .section .rodata
lookup:
    .byte   0x5e, 0x4d, 0x3c, 0x2b, 0x1a, 0x02, 1, 0
success:
    .ascii  "Fixture accepted flush timeout.\n"
    .equ    success_len, .-success
    .section .data
command:
    .byte   1
    .short  0x0c28
    .byte   4
handle:
    .short  0, 4000

    .macro  dialogue
# The fixture returns an eight-byte lookup prefix followed by a handle,
# modeling the request buffer after HCIGETCONNINFO without a device ioctl.
    send_packet lookup, 8
    movl    %r12d, %edi
    leaq    packet(%rip), %rsi
    movl    $11, %edx
    xorl    %eax, %eax
    syscall
    cmpq    $10, %rax
    jne     .Lfail
    movq    lookup(%rip), %rax
    cmpq    %rax, packet(%rip)
    jne     .Lfail
    movw    packet+8(%rip), %ax
    movw    %ax, handle(%rip)
    send_packet command, 8
.Lnext:
    receive
    cmpb    $14, 1(%rsi)
    jne     .Lnext
    cmpl    $6, %eax
    jb      .Lfail
    cmpw    $0x0c28, 4(%rsi)
    jne     .Lnext
    cmpl    $9, %eax
    jne     .Lfail
    cmpb    $0, 6(%rsi)
    jne     .Lfail
    movw    handle(%rip), %ax
    cmpw    %ax, 7(%rsi)
    jne     .Lfail
    movl    $1, %edi
    leaq    success(%rip), %rsi
    movl    $success_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    .endm
    .include "../controller.inc"
