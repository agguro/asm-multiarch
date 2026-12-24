# =============================================================================
# Project:      asm-linux-maintenance
# File:         pointer_probe.s
# Description:  Distinguish borrowed mutable slots from a value snapshot.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .data
    .balign 8
.Lpointer:
    .quad   .Lbytes
.Llength:
    .quad   2
.Lbytes:
    .ascii  "ab"

    .section .text
# Function:     _start
# Input:        None.
# Output:       Exit 0 if all slot and value checks pass, 1 otherwise.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    leaq    .Lpointer(%rip), %r12
    leaq    .Llength(%rip), %r13
    leaq    .Lbytes(%rip), %r14
    movq    %r12, %rsi
    movq    %r13, %rdx
    call    SetStringPointer@PLT
    call    GetStringPointer@PLT
    .if REDIRECT
    cmpq    %r12, %rsi
    jne     .Lfail
    cmpq    %r13, %rdx
    jne     .Lfail
    .else
    cmpq    hellostring.pointer@GOTPCREL(%rip), %rsi
    jne     .Lfail
    cmpq    hellostring.length@GOTPCREL(%rip), %rdx
    jne     .Lfail
    .endif

    # Update both supplied slots after the setter has returned.
    incq    (%r12)
    decq    (%r13)
    call    GetString@PLT
    .if REDIRECT
    cmpq    (%r12), %rsi
    jne     .Lfail
    cmpq    $1, %rdx
    jne     .Lfail
    .else
    cmpq    %r14, %rsi
    jne     .Lfail
    cmpq    $2, %rdx
    jne     .Lfail
    .endif

    # A value setter must write through the slots it currently advertises.
    movq    %r14, %rsi
    xorl    %edx, %edx
    call    SetString@PLT
    call    GetString@PLT
    cmpq    %r14, %rsi
    jne     .Lfail
    testq   %rdx, %rdx
    jne     .Lfail
    cmpq    $(1-REDIRECT), (%r13)
    jne     .Lfail
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start
    .section .note.GNU-stack,"",@progbits
