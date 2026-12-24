# =============================================================================
# Project:      asm-linux-maintenance
# File:         client.inc
# Description:  Prepare a Bluetooth endpoint and send the six-byte greeting.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
hello:
    .ascii  "hello!"
failure:
    .ascii  "uh oh\n"
    .ifndef radio
peer:
    .short  1
    .asciz  "./peer.sock"
    .equ    peer_len, .-peer
    .endif

    .section .text
    .global _start
    .type   _start, @function
_start:
    load_address
    leaq    destination(%rip), %rdi
    call    parse_bdaddr
    testl   %eax, %eax
    jne     .Lerror
    .ifdef  radio
    movl    $31, %edi                   # AF_BLUETOOTH
    movl    $protocol, %edx
    .else
    movl    $1, %edi                    # AF_UNIX fixture uses the same socket type.
    xorl    %edx, %edx
    .endif
    movl    $socket_type, %esi
    movl    $41, %eax
    syscall
    testq   %rax, %rax
    js      .Lerror
    movl    %eax, %r12d
    movl    %eax, %edi
    .ifdef  radio
    leaq    endpoint(%rip), %rsi
    movl    $endpoint_len, %edx
    .else
    leaq    peer(%rip), %rsi
    movl    $peer_len, %edx
    .endif
    movl    $42, %eax
    syscall
    testq   %rax, %rax
    js      .Lerror
    .ifndef radio
    movl    $1, %edi                    # Fixture exposes the exact address bytes.
    leaq    endpoint(%rip), %rsi
    movl    $endpoint_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    .endif
    movl    %r12d, %edi
    leaq    hello(%rip), %rsi
    movl    $6, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    movl    %r12d, %edi
    movl    $3, %eax
    syscall
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $6, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
