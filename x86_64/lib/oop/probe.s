# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Verify bit method carry after callbacks destroy flags.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "oop/bit.inc"
    .section .data
    bit_object sample
counts:
    .long   0, 0, 0
    .section .text
    .global _start
    .type   _start, @function
_start:
    bit_bind sample, on_changed, changed
    bit_bind sample, on_set, set_hook
    bit_bind sample, on_reset, reset_hook
    bit_call sample, bit_set
    jnc     .Lfail
    bit_call sample, bit_set
    jc      .Lfail
    bit_call sample, bit_reset
    jnc     .Lfail
    movb    $1, %dl
    bit_call sample, bit_load
    jnc     .Lfail
    bit_call sample, bit_invert
    jnc     .Lfail
    bit_call sample, bit_get
    testb   %dl, %dl
    jne     .Lfail
    cmpl    $4, counts(%rip)
    jne     .Lfail
    cmpl    $3, counts+4(%rip)
    jne     .Lfail
    cmpl    $2, counts+8(%rip)
    jne     .Lfail
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

# Each callback receives the object in RDI. Check alignment and then
# overwrite volatile state before returning to the method.
changed:
    incl    counts(%rip)
    jmp     verify
set_hook:
    incl    counts+4(%rip)
    jmp     verify
reset_hook:
    incl    counts+8(%rip)
verify:
    leaq    sample(%rip), %rax
    cmpq    %rdi, %rax
    jne     .Lfail
    movq    %rsp, %rax
    andl    $15, %eax
    cmpl    $8, %eax
    jne     .Lfail
    xorl    %edi, %edi
    xorl    %edx, %edx
    ret
    .section .note.GNU-stack,"",@progbits
