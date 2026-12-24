# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Probe the RFLAGS ID bit and print the CPUID leaf zero vendor.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    ID_BIT, 21
    .equ    SYS_exit, 60

    .section .rodata
.Lunsupported:
    .ascii  "CPUID is not supported\n"
    .equ    ERROR_LEN, . - .Lunsupported

    .if     ARCHIVE
    .section .data
    .endif
.Lprefix:
    .ascii  "The processor Vendor ID is '"
    .equ    PREFIX_LEN, . - .Lprefix
    .if     !ARCHIVE
    .section .bss
    .endif
.Lvendor:
    .skip   12
    .if     !ARCHIVE
    .section .rodata
    .endif
.Lsuffix:
    .ascii  "'\n"
    .equ    SUFFIX_LEN, . - .Lsuffix

    .section .text
# Emit one known-size span and stop on a reported write failure.
    .macro emit address, count
    movl    $1, %edi
    leaq    \address(%rip), %rsi
    movl    $\count, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    .endm

# Function:     _start
# Input:        No arguments; requires normal Linux user-mode CPUID access.
# Output:       Vendor line on stdout; exit 1 if unsupported or write fails.
# Clobbers:     Process entry. All flag transfers balance before calls.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    pushfq
    .cfi_adjust_cfa_offset 8
    popq    %rcx
    .cfi_adjust_cfa_offset -8
    movq    %rcx, %rax
    xorq    $(1 << ID_BIT), %rax
    pushq   %rax
    .cfi_adjust_cfa_offset 8
    popfq
    .cfi_adjust_cfa_offset -8
    pushfq
    .cfi_adjust_cfa_offset 8
    popq    %rax
    .cfi_adjust_cfa_offset -8

    # Restore before comparing: POPFQ would overwrite the comparison ZF.
    pushq   %rcx
    .cfi_adjust_cfa_offset 8
    popfq
    .cfi_adjust_cfa_offset -8
    xorq    %rcx, %rax
    .if     ARCHIVE
    shrq    $ID_BIT, %rax
    andl    $1, %eax
    .else
    testq   $(1 << ID_BIT), %rax
    .endif
    jz      .Lmissing

    # Leaf zero returns three little-endian chunks, not in alphabetic order.
    xorl    %eax, %eax
    cpuid
    movl    %ebx, .Lvendor(%rip)
    movl    %edx, .Lvendor+4(%rip)
    movl    %ecx, .Lvendor+8(%rip)
    .if     ARCHIVE
    emit    .Lprefix, PREFIX_LEN+12+SUFFIX_LEN
    .else
    emit    .Lprefix, PREFIX_LEN
    emit    .Lvendor, 12
    emit    .Lsuffix, SUFFIX_LEN
    .endif
    xorl    %edi, %edi
    jmp     .Lexit
.Lmissing:
    emit    .Lunsupported, ERROR_LEN
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, . - _start

    .section .note.GNU-stack,"",@progbits
