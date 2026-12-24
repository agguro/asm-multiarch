# =============================================================================
# Project:      asm-linux-maintenance
# File:         length_test.s
# Description:
#   Test both library entry points on all starting alignments. Guard the
#   second page, and vary the length and position of the final byte.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    PAGE, 4096
    .equ    SYS_MPROTECT, 10
    .equ    SYS_EXIT, 60

    .section .bss
    .balign PAGE
.Lbytes:
    .zero   PAGE
.Lguard:
    .zero   PAGE

    .section .text
# Function:     _start
#   No input. Exit 0 for agreement, 1 for mismatches, 2 on mprotect failure.
#   r12 points to the terminator; r13 is the length. Guard-page overreads
#   are fatal. Nonvolatile registers keep state across both calls.
    .global _start
    .type   _start, @function
_start:
    leaq    .Lguard(%rip), %rdi
    movl    $PAGE, %esi
    xorl    %edx, %edx              # PROT_NONE
    movl    $SYS_MPROTECT, %eax
    syscall
    movl    $2, %edi
    testq   %rax, %rax
    jnz     .Lexit
    leaq    .Lguard-1(%rip), %r12
    movl    $16, %r14d
    movl    $123, %ebx
    movl    $456, %ebp
    movl    $789, %r15d

.Lend_position:
    leaq    .Lbytes(%rip), %rdi
    movl    $PAGE, %ecx
    movb    $1, %al                 # 0x01 after NUL exercises borrow propagation
    rep stosb
    movb    $0, (%r12)
    xorl    %r13d, %r13d
.Llength_case:
    movq    %r12, %rdi
    subq    %r13, %rdi
    movb    $0, -1(%rdi)           # Must ignore preceding zeros
    call    strlen
    cmpq    %r13, %rax
    jne     .Lfail
    movq    %r12, %rdi
    subq    %r13, %rdi
    call    strlen_sse2
    cmpq    %r13, %rax
    jne     .Lfail
    cmpq    $123, %rbx
    jne     .Lfail
    cmpq    $456, %rbp
    jne     .Lfail
    cmpq    $789, %r15
    jne     .Lfail

    # Grow backwards; replace the previous sentinel with a non-ASCII byte.
    movq    %r12, %rdi
    subq    %r13, %rdi
    movb    $0x80, -1(%rdi)
    incq    %r13
    cmpq    $257, %r13
    jbe     .Llength_case
    decq    %r12
    decl    %r14d
    jnz     .Lend_position
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $1, %edi
.Lexit:
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start
    .section .note.GNU-stack, "", @progbits
