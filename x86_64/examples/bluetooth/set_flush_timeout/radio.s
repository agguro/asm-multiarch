# =============================================================================
# Project:      asm-linux-maintenance
# File:         radio.s
# Description:  Configure automatic flush on an existing local ACL connection.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    hcigetconninfo, 0x800448d5
    .equ    write_flush, 0x0c28
    .section .rodata
adapter:
    .short  31, 0, 0                    # AF_BLUETOOTH, hci0, raw channel
    .balign 4
filter:
    .long   1<<4, 1<<14, 0              # Event packets, command complete
    .short  write_flush, 0
deadline:
    .quad   2, 0
success:
    .ascii  "Flush timeout successfully configured!\n"
    .equ    success_size, .-success
failure:
    .ascii  "Expected an existing ACL connection on an isolated test adapter.\n"
    .equ    failure_size, .-failure
    .section .bss
address:
    .skip   6

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)                  # No built-in device address.
    jne     .Lerror
    leaq    address(%rip), %rdi
    movq    16(%rsp), %rsi
    call    parse_bdaddr
    testl   %eax, %eax
    jne     .Lerror
    leaq    address(%rip), %rdi
    movl    $1600, %esi                 # One second on the local test link.
    call    set_flush_timeout
    testq   %rax, %rax
    js      .Lerror
    movl    $1, %edi
    leaq    success(%rip), %rsi
    movl    $success_size, %edx
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    jmp     .Lexit
.Lerror:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_size, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

# Function:     set_flush_timeout
# Input:        RDI six bytes in socket order, ESI timeout in 625 us units.
# Output:       RAX zero for acknowledged success or negative on failure.
# Clobbers:     Caller-saved registers and flags. No discovery or connection.
    .global set_flush_timeout
    .type   set_flush_timeout, @function
set_flush_timeout:
    pushq   %r12
    subq    $336, %rsp                   # 64-byte lookup, command, event
    cmpl    $0x7ff, %esi                # Automatic flush supports 0..0x7ff.
    ja      .Linvalid
    movw    %si, 70(%rsp)
    movl    (%rdi), %eax
    movl    %eax, (%rsp)
    movw    4(%rdi), %ax
    movw    %ax, 4(%rsp)
    movw    $1, 6(%rsp)
    movl    $41, %eax
    movl    $31, %edi
    movl    $3, %esi
    movl    $1, %edx
    syscall
    testq   %rax, %rax
    js      .Lreturn
    movl    %eax, %r12d
    movl    %eax, %edi
    movl    $49, %eax
    leaq    adapter(%rip), %rsi
    movl    $6, %edx
    syscall
    testq   %rax, %rax
    js      .Lclose
    movl    $16, %eax
    movl    $hcigetconninfo, %esi
    movq    %rsp, %rdx
    syscall
    testq   %rax, %rax
    js      .Lclose
    movl    $54, %eax                   # SOL_HCI, HCI_FILTER
    xorl    %esi, %esi
    movl    $2, %edx
    leaq    filter(%rip), %r10
    movl    $16, %r8d
    syscall
    testq   %rax, %rax
    js      .Lclose
    movl    $54, %eax                   # SOL_SOCKET, SO_RCVTIMEO
    movl    $1, %esi
    movl    $20, %edx
    leaq    deadline(%rip), %r10
    syscall
    testq   %rax, %rax
    js      .Lclose
    movl    $0x040c2801, 64(%rsp)
    movw    8(%rsp), %ax
    movw    %ax, 68(%rsp)
    movl    $1, %eax
    leaq    64(%rsp), %rsi
    movl    $8, %edx
    syscall
    cmpq    $8, %rax
    jne     .Lio
    xorl    %eax, %eax
    leaq    72(%rsp), %rsi
    movl    $259, %edx
    syscall
    cmpq    $9, %rax
    jne     .Lio
    cmpw    $0x0e04, (%rsi)
    jne     .Lio
    cmpb    $6, 2(%rsi)
    jne     .Lio
    cmpw    $write_flush, 4(%rsi)
    jne     .Lio
    cmpb    $0, 6(%rsi)
    jne     .Lio
    movw    8(%rsp), %ax
    cmpw    %ax, 7(%rsi)
    jne     .Lio
    xorl    %eax, %eax
    jmp     .Lclose
.Lio:
    movq    $-5, %rax
.Lclose:
    movq    %rax, %r9
    movl    %r12d, %edi
    movl    $3, %eax
    syscall
    movq    %r9, %rax
    jmp     .Lreturn
.Linvalid:
    movq    $-22, %rax
.Lreturn:
    addq    $336, %rsp
    popq    %r12
    ret
    .size   set_flush_timeout, .-set_flush_timeout

    .section .note.GNU-stack,"",@progbits
