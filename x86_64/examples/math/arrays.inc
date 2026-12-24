# =============================================================================
# Project:      asm-linux-maintenance
# File:         arrays.inc
# Description:  Print indexed array sums using the SysV variadic ABI.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .bss
    .balign 64
result:
    .skip   64

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    result(%rip), %r12
    leaq    array_a(%rip), %r13
    leaq    array_b(%rip), %r14
    movq    %r12, %rdi
    movq    %r13, %rsi
    movq    %r14, %rdx
    .ifdef  counted
    movl    $count, %ecx
    .endif
    call    kernel
    leaq    fmt_header(%rip), %rdi
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
    xorl    %ebx, %ebx
.Lprint:
    leaq    fmt_val(%rip), %rdi
    movl    %ebx, %esi
    xorl    %eax, %eax
    .ifdef  quadwords
    movq    (%r13,%rbx,8), %rdx
    movq    (%r14,%rbx,8), %rcx
    movq    (%r12,%rbx,8), %r8
    .else
    .ifdef  dwords
    movl    (%r12,%rbx,4), %edx
    .else
    # Promote binary32 arguments to double and report their count in AL.
    .ifdef  counted
    cvtss2sd (%r13,%rbx,4), %xmm0
    cvtss2sd (%r14,%rbx,4), %xmm1
    cvtss2sd (%r12,%rbx,4), %xmm2
    movl    $3, %eax
    .else
    cvtss2sd (%r12,%rbx,4), %xmm0
    movl    $1, %eax
    .endif
    .endif
    .endif
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
    incl    %ebx
    cmpl    $count, %ebx
    jb      .Lprint
    .ifdef  msg_done
    leaq    msg_done(%rip), %rdi
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
    .endif
    xorl    %edi, %edi
    call    fflush@PLT                  # SYS_exit would discard buffered output
    testl   %eax, %eax
    jnz     .Lbad
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
