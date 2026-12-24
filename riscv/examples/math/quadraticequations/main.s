# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Reconstruct quadratic equations from d, x1 and x2 via CGI.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "request.inc"
    .include "fraction.inc"
    .include "linux.inc"

    .section .bss
response:
    .skip   1024                    # Two sets of three terms plus framing

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n{\"d\":\""
header_end:
first:
    .ascii  "\",\"x1\":\""
first_end:
second:
    .ascii  "\",\"x2\":\""
second_end:
equation:
    .ascii  "\",\"equation\":\""
equation_end:
tail:
    .ascii  "\"}"
tail_end:
basic:
    .ascii  "ax²=0"
basic_end:
unequal:
    .ascii  "if D=0, x1 and x2 cannot be the different."
unequal_end:
equal:
    .ascii  "if D<>0, x1 and x2 cannot be the equal."
equal_end:
factor:
    .ascii  "a("
factor_end:
family:
    .ascii  ")=0 for any a in R<br><br>"
family_end:
zero:
    .ascii  "=0<br><br>"
zero_end:

    .macro  append label
    lla     a0, \label
    lla     a1, \label\()_end
    sub     a1, a1, a0
.Lappend\@:
    lbu     a2, 0(a0)
    addi    a0, a0, 1
    sb      a2, 0(s1)
    addi    s1, s1, 1
    addi    a1, a1, -1
    bne     a1, zero, .Lappend\@
    .endm
    .macro  signed field
    lla     a0, \field
    ld      a0, 0(a0)
    bgez    a0, .Lpositive\@
    li      a1, '-'
    sb      a1, 0(s1)
    addi    s1, s1, 1
    neg     a0, a0
.Lpositive\@:
    mv      a1, s1
    call    decimal
    mv      s1, a1
    .endm
    .macro  coefficient index
    lla     a0, coefficients+\index*stride
    mv      a2, s5
    invoke  load_method
    invoke  simplify_method
    .endm
    .macro  multiply reg
    mulh    a2, a1, \reg
    mul     a1, a1, \reg
    srai    t6, a1, 63
    bne     a2, t6, .Lbad
    .endm

    .section .text
    .p2align 2
# Linux entry. Retain response cursor s1, d and roots in s2-s4,
# common denominator in s5. Reject overflow before sending any bytes.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    slli    a0, a0, 3
    add     a0, sp, a0
    addi    a0, a0, 16
    call    read_form
    lla     s1, response
    append  header
    signed  d
    append  first
    signed  root1
    append  second
    signed  root2
    append  equation
    lla     s2, d
    ld      s2, 0(s2)
    lla     s3, root1
    ld      s3, 0(s3)
    lla     s4, root2
    ld      s4, 0(s4)
    beqz    s2, .Ldouble

# D = d² = a²(x1-x2)². Choose a = d/(x1-x2).
# Subtraction overflows when unlike signs give the wrong sign for s3 - s4.
    sub     s5, s3, s4
    xor     a2, s3, s4
    xor     a3, s3, s5
    and     a2, a2, a3
    bltz    a2, .Lbad
    beq     s5, zero, .Lequal
    mv      a1, s2
    coefficient 0
# Addition overflows when the result differs in sign from both operands.
    add     a1, s3, s4
    xor     a2, s3, a1
    xor     a3, s4, a1
    and     a2, a2, a3
    bltz    a2, .Lbad
    multiply s2
# Only INT64_MIN stays negative under negation.
    mv      a2, a1
    neg     a1, a1
    and     a2, a2, a1
    bltz    a2, .Lbad
    coefficient 1
    mv      a1, s3
    multiply s4
    multiply s2
    coefficient 2
    j       .Lpair
.Ldouble:
    bne     s3, s4, .Lunequal
    beqz    s3, .Lbasic
    li      s5, 1                   # Expand a(x-x1)² with free scale
    li      a1, 1
    coefficient 0
    li      a1, -2
    multiply s3
    coefficient 1
    mv      a1, s3
    multiply s3
    coefficient 2
.Lpair:
    li      s6, 2
.Lpolynomial:
    bnez    s2, .Lterms
    append  factor
.Lterms:
    lla     s7, coefficients
    li      s8, 2
.Lterm:
    mv      a0, s7
    mv      a1, s1
    mv      a2, s8
    invoke  write_method
    mv      s1, a0
    lw      a1, sign(s7)
    neg     a1, a1                  # Opposite sign for the next polynomial
    sw      a1, sign(s7)
    addi    s7, s7, stride
    addi    s8, s8, -1
    bgez    s8, .Lterm
    beqz    s2, .Lfamily
    append  zero
    j       .Lnext
.Lfamily:
    append  family
.Lnext:
    addi    s6, s6, -1
    bne     s6, zero, .Lpolynomial
    j       .Lsend
.Lbasic:
    append  basic
    j       .Lsend
.Lequal:
    append  equal
    j       .Lsend
.Lunequal:
    append  unequal
.Lsend:
    append  tail
    lla     a1, response
    sub     a2, s1, a1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
.Lok:
    mv      a0, zero
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
