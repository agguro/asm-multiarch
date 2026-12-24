# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:
#   Test-only wrapper: verify the sort leaves the SysV nonvolatile registers
#   and direction flag intact, and collect its two integer results.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
# Function:     probe
#   rdi = writable vector, rsi = count, rdx = two writable uint64 counters.
#   Returns 0 on success, 1 on an ABI discrepancy. Volatile registers and
#   arithmetic flags clobbered. Seven pushes align the nested call.
    .global probe
    .type   probe, @function
probe:
    pushq   %rbp
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    pushq   %r14
    pushq   %r15
    pushq   %rdx
    movl    $11, %ebp
    movl    $22, %ebx
    movl    $33, %r12d
    movl    $44, %r13d
    movl    $55, %r14d
    movl    $66, %r15d
    call    bubble_sort
    popq    %rcx
    movq    %rax, (%rcx)
    movq    %rdx, 8(%rcx)
    movl    $1, %eax
    pushfq
    popq    %rdx
    cld
    testl   $0x400, %edx            # DF must be clear when returning to C ABI
    jnz     .Lrestore
    cmpq    $11, %rbp
    jne     .Lrestore
    cmpq    $22, %rbx
    jne     .Lrestore
    cmpq    $33, %r12
    jne     .Lrestore
    cmpq    $44, %r13
    jne     .Lrestore
    cmpq    $55, %r14
    jne     .Lrestore
    cmpq    $66, %r15
    jne     .Lrestore
    xorl    %eax, %eax
.Lrestore:
    popq    %r15
    popq    %r14
    popq    %r13
    popq    %r12
    popq    %rbx
    popq    %rbp
    ret
    .size   probe, .-probe
    .section .note.GNU-stack, "", @progbits
