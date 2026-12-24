// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Reconstruct quadratic equations from d, x1 and x2 via CGI.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "request.inc"
    .include "fraction.inc"
    .include "linux.inc"

    .section .bss
response:
    .skip   1024                        // Two sets of three terms plus framing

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
    adr     x0, \label
    mov     w1, #\label\()_len
.Lappend\@:
    ldrb    w2, [x0], #1
    strb    w2, [x19], #1
    subs    w1, w1, #1
    b.ne    .Lappend\@
    .endm
    .macro  signed field
    ldr     x0, \field
    tbz     x0, #63, .Lpositive\@
    mov     w1, #'-'
    strb    w1, [x19], #1
    neg     x0, x0
.Lpositive\@:
    mov     x1, x19
    bl      decimal
    mov     x19, x1
    .endm
    .macro  coefficient index
    adr     x0, coefficients+\index*stride
    mov     x2, x23
    invoke  load_method
    invoke  simplify_method
    .endm
    .macro  multiply reg
    smulh   x2, x1, \reg
    mul     x1, x1, \reg
    cmp     x2, x1, asr #63         // High half must equal sign extension
    b.ne    .Lbad
    .endm

    .section .text
    .p2align 2
// Linux entry. Retain response cursor x19, d and roots in x20-x22,
// common denominator in x23. Reject overflow before sending any bytes.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    add     x0, sp, x0, lsl #3
    add     x0, x0, #16
    bl      read_form
    adr     x19, response
    append  header
    signed  d
    append  first
    signed  root1
    append  second
    signed  root2
    append  equation
    ldr     x20, d
    ldr     x21, root1
    ldr     x22, root2
    cbz     x20, .Ldouble

    // D = d² = a²(x1-x2)². Choose a = d/(x1-x2).
    subs    x23, x21, x22
    b.vs    .Lbad
    b.eq    .Lequal
    mov     x1, x20
    coefficient 0
    adds    x1, x21, x22
    b.vs    .Lbad
    multiply x20
    negs    x1, x1
    b.vs    .Lbad
    coefficient 1
    mov     x1, x21
    multiply x22
    multiply x20
    coefficient 2
    b       .Lpair
.Ldouble:
    cmp     x21, x22
    b.ne    .Lunequal
    cbz     x21, .Lbasic
    mov     x23, #1                 // Expand a(x-x1)² with free scale
    mov     x1, #1
    coefficient 0
    mov     x1, #-2
    multiply x21
    coefficient 1
    mov     x1, x21
    multiply x21
    coefficient 2
.Lpair:
    mov     w24, #2
.Lpolynomial:
    cbnz    x20, .Lterms
    append  factor
.Lterms:
    adr     x25, coefficients
    mov     w26, #2
.Lterm:
    mov     x0, x25
    mov     x1, x19
    mov     w2, w26
    invoke  write_method
    mov     x19, x0
    ldr     w1, [x25, #sign]
    neg     w1, w1                  // Opposite sign for the next polynomial
    str     w1, [x25, #sign]
    add     x25, x25, #stride
    subs    w26, w26, #1
    b.pl    .Lterm
    cbz     x20, .Lfamily
    append  zero
    b       .Lnext
.Lfamily:
    append  family
.Lnext:
    subs    w24, w24, #1
    b.ne    .Lpolynomial
    b       .Lsend
.Lbasic:
    append  basic
    b       .Lsend
.Lequal:
    append  equal
    b       .Lsend
.Lunequal:
    append  unequal
.Lsend:
    append  tail
    adr     x1, response
    sub     x2, x19, x1
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
.Lok:
    mov     w0, wzr
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
