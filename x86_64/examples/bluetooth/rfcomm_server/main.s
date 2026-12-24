# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Accept one stream, display its peer and receive one data block.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
local:
    .ifdef  radio
    .short  31
    .skip   6
    .byte   1, 0
    .else
    .short  1
path:
    .asciz  "./peer.sock"
    .endif
    .equ    local_len, .-local
ready:
    .ascii  "ready\n"
    .section .data
remote:
    .short  31
    .byte   0x5e, 0x4d, 0x3c, 0x2b, 0x1a, 0x02, 1, 0
length:
    .long   10
accepted:
    .ascii  "accepted connection from "
address:
    .skip   18
    .equ    accepted_len, .-accepted
message:
    .ascii  "received ["
payload:
    .skip   1026                        # 1024 bytes plus closing bracket and LF

    .section .text
    .global _start
    .type   _start, @function
_start:
    .ifdef  radio
    movl    $31, %edi
    movl    $3, %edx
    .else
    movl    $1, %edi
    xorl    %edx, %edx
    .endif
    movl    $1, %esi
    movl    $41, %eax
    syscall
    testq   %rax, %rax
    js      .Lfail
    movl    %eax, %r12d
    movl    %eax, %edi
    leaq    local(%rip), %rsi
    movl    $local_len, %edx
    movl    $49, %eax
    syscall
    testq   %rax, %rax
    js      .Lfail
    movl    $50, %eax
    movl    $1, %esi
    syscall
    testq   %rax, %rax
    js      .Lcleanup
    .ifndef radio
    movl    $2, %edi
    leaq    ready(%rip), %rsi
    movl    $6, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lcleanup
    .endif
    movl    %r12d, %edi
    .ifdef  radio
    leaq    remote(%rip), %rsi
    leaq    length(%rip), %rdx
    .else
    xorl    %esi, %esi
    xorl    %edx, %edx
    .endif
    movl    $43, %eax
    syscall
    testq   %rax, %rax
    js      .Lcleanup
    movl    %eax, %r13d
    leaq    address(%rip), %rdi
    leaq    remote+2(%rip), %rsi
    call    format_bdaddr
    movb    $10, address+17(%rip)
    movl    $2, %edi
    leaq    accepted(%rip), %rsi
    movl    $accepted_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lcleanup
.Lread:
    movl    %r13d, %edi
    leaq    payload(%rip), %rsi
    movl    $1024, %edx
    xorl    %eax, %eax
    syscall
    cmpq    $-4, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lcleanup
    jz      .Lok
    movw    $0x0a5d, (%rsi,%rax)
    leaq    12(%rax), %rdx
    leaq    message(%rip), %rsi
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lcleanup
.Lok:
    xorl    %ebx, %ebx
    jmp     .Lrelease
.Lcleanup:
    movl    $1, %ebx
.Lrelease:
    .ifndef radio
    leaq    path(%rip), %rdi            # This process successfully bound the path.
    movl    $87, %eax
    syscall
    .endif
    movl    %ebx, %edi
    jmp     .Lexit
.Lfail:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax                   # Both descriptors close at process exit.
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
