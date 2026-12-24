# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe_u128.s
# Description:  Adapt a SysV call to the original RDX:RAX formatter convention
#               and check the saved registers and arithmetic flags.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     probe_u128
# Input:        rdi = writable digit buffer, rsi = low half, rdx = high half.
# Output:       eax = 0 for intact state, 1 for a mismatch.
# Clobbers:     SysV volatile registers and flags. Restores DF before return.
    .global probe_u128
    .type   probe_u128, @function
probe_u128:
    pushq   %rbx
    pushq   %rdi
    pushq   %rdx
    movq    %rsi, %rax
    movl    $123, %ebx
    movl    $456, %ecx
    movl    $789, %r8d
    cmpq    %rax, %rax
    stc
    call    format_u128
    pushfq
    popq    %r9
    cld
    andl    $0xcd5, %r9d                # OF, DF, SF, ZF, AF, PF, CF
    cmpl    $0x45, %r9d                 # Equal compare plus carry
    jne     .Lbad
    cmpq    %rsi, %rax
    jne     .Lbad
    cmpq    (%rsp), %rdx
    jne     .Lbad
    cmpq    8(%rsp), %rdi
    jne     .Lbad
    cmpq    $123, %rbx
    jne     .Lbad
    cmpq    $456, %rcx
    jne     .Lbad
    cmpq    $789, %r8
    jne     .Lbad
    xorl    %eax, %eax
    jmp     .Lreturn
.Lbad:
    movl    $1, %eax
.Lreturn:
    addq    $16, %rsp
    popq    %rbx
    ret
    .size   probe_u128, .-probe_u128

    .section .note.GNU-stack,"",@progbits
