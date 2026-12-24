# =============================================================================
# Project:      asm-linux-maintenance
# File:         bit.s
# Description:  Indirect methods and optional callbacks from OOP/Bit class.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "oop/bit.inc"
    .section .text

# Function:     BITGet
# Input:        rax = address of the object's Get method slot.
# Output:       dl = bit value.
# Clobbers:     None beyond dl.
    .global BITGet
    .type   BITGet, @function
BITGet:
    movb    -bit_get(%rax), %dl
    ret
    .size   BITGet, .-BITGet

# Function:     BITSet, BITReset, BITLoad, BITInvert
# Input:        rax = address of the method slot, dl = 0 or 1 for Load.
# Output:       dl = new value, carry set exactly when the value changed.
# Clobbers:     SysV caller-saved registers and flags. Handlers receive rdi
#               pointing at the object and must not mutate it recursively.
    .global BITSet, BITReset, BITLoad, BITInvert
    .type   BITSet, @function
BITSet:
    leaq    -bit_set(%rax), %rdi
    movb    $1, %dl
    jmp     .Lupdate
    .size   BITSet, .-BITSet

    .type   BITReset, @function
BITReset:
    leaq    -bit_reset(%rax), %rdi
    movb    $0, %dl
    jmp     .Lupdate
    .size   BITReset, .-BITReset

    .type   BITLoad, @function
BITLoad:
    leaq    -bit_load(%rax), %rdi
    jmp     .Lupdate
    .size   BITLoad, .-BITLoad

    .type   BITInvert, @function
BITInvert:
    leaq    -bit_invert(%rax), %rdi
    movb    bit_value(%rdi), %dl
    xorb    $1, %dl
    jmp     .Lupdate
    .size   BITInvert, .-BITInvert

    .type   .Lupdate, @function
.Lupdate:
    pushq   %rbx
    subq    $16, %rsp
    movq    %rdi, %rbx
    cmpb    %dl, bit_value(%rbx)
    setne   (%rsp)                      # Callbacks may destroy all flags
    je      .Lnotify
    movb    %dl, bit_value(%rbx)
    movq    on_changed(%rbx), %rax
    testq   %rax, %rax
    jz      .Lnotify
    call    *%rax
.Lnotify:
    movq    %rbx, %rdi
    movq    on_set(%rbx), %rax
    cmpb    $0, bit_value(%rbx)
    cmoveq  on_reset(%rbx), %rax
    testq   %rax, %rax
    jz      .Lreturn
    call    *%rax
.Lreturn:
    movb    bit_value(%rbx), %dl
    movzbl  (%rsp), %eax
    addq    $16, %rsp
    popq    %rbx
    btl     $0, %eax                     # Restore the documented carry result
    ret
    .size   .Lupdate, .-.Lupdate

    .section .note.GNU-stack,"",@progbits
