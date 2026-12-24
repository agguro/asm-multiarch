# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Reconstruct quadratic equations from d, x1 and x2 via CGI.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "request.inc"
    .include "fraction.inc"
    .equ    SYS_exit, 60

    .section .bss
response:
    .skip   1024                        # Two sets of three terms plus framing

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n{\"d\":\""
    .equ    header_len, .-header
first:
    .ascii  "\",\"x1\":\""
    .equ    first_len, .-first
second:
    .ascii  "\",\"x2\":\""
    .equ    second_len, .-second
equation:
    .ascii  "\",\"equation\":\""
    .equ    equation_len, .-equation
tail:
    .ascii  "\"}"
    .equ    tail_len, .-tail
basic:
    .ascii  "ax²=0"
    .equ    basic_len, .-basic
unequal:
    .ascii  "if D=0, x1 and x2 cannot be the different."
    .equ    unequal_len, .-unequal
equal:
    .ascii  "if D<>0, x1 and x2 cannot be the equal."
    .equ    equal_len, .-equal
factor:
    .ascii  "a("
    .equ    factor_len, .-factor
family:
    .ascii  ")=0 for any a in R<br><br>"
    .equ    family_len, .-family
zero:
    .ascii  "=0<br><br>"
    .equ    zero_len, .-zero

    .macro  append label
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %ecx
    rep movsb
    .endm

    .macro  signed field
    movq    \field(%rip), %rax
    testq   %rax, %rax
    jns     1f
    movb    $'-', (%rdi)
    incq    %rdi
    negq    %rax
1:
    call    decimal
    .endm

    .macro  coefficient index
    leaq    coefficients+\index*stride(%rip), %rsi
    movq    %r13, %rdx
    invoke  load_method
    invoke  simplify_method
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %r12       # Skip argc, argv and its NULL
    call    read_form
    leaq    response(%rip), %rdi
    append  header
    signed  d
    append  first
    signed  x1
    append  second
    signed  x2
    append  equation

    movq    d(%rip), %r12
    movq    x1(%rip), %r14
    movq    x2(%rip), %r15
    testq   %r12, %r12
    jz      .Ldouble

    # D = d² = a²(x1-x2)². Choose a = d/(x1-x2), then negate
    # every coefficient for the opposite square root.
    movq    %r14, %r13
    subq    %r15, %r13
    jo      .Lbad
    jz      .Lequal
    movq    %r12, %rax
    coefficient 0
    movq    %r14, %rax
    addq    %r15, %rax
    jo      .Lbad
    imulq   %r12, %rax
    jo      .Lbad
    negq    %rax
    jo      .Lbad
    coefficient 1
    movq    %r14, %rax
    imulq   %r15, %rax
    jo      .Lbad
    imulq   %r12, %rax
    jo      .Lbad
    coefficient 2
    jmp     .Lpair

.Ldouble:
    cmpq    %r14, %r15
    jne     .Lunequal
    testq   %r14, %r14
    jz      .Lbasic
    # Equal roots leave the scale free. Expand a(x-x1)².
    movl    $1, %r13d
    movl    $1, %eax
    coefficient 0
    imulq   $-2, %r14, %rax
    jo      .Lbad
    coefficient 1
    movq    %r14, %rax
    imulq   %r14, %rax
    jo      .Lbad
    coefficient 2

.Lpair:
    movl    $2, %ebp
.Lpolynomial:
    testq   %r12, %r12
    jnz     .Lterms
    append  factor
.Lterms:
    leaq    coefficients(%rip), %rsi
    movl    $2, %ebx
.Lterm:
    invoke  write_method
    negl    sign(%rsi)
    addq    $stride, %rsi
    decl    %ebx
    jns     .Lterm
    testq   %r12, %r12
    jz      .Lfamily
    append  zero
    jmp     .Lnext
.Lfamily:
    append  family
.Lnext:
    decl    %ebp
    jnz     .Lpolynomial
    jmp     .Lsend
.Lbasic:
    append  basic
    jmp     .Lsend
.Lequal:
    append  equal
    jmp     .Lsend
.Lunequal:
    append  unequal
.Lsend:
    append  tail
    leaq    response(%rip), %rsi
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
