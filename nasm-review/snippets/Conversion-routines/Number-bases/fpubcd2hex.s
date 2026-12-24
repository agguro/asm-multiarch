# Source: nasm-archive/snippets/Conversion-routines/Number-bases/fpubcd2hex.asm
# description: Convert a bcd number from memory into hexadecimal using the fpu.
.intel_syntax noprefix
.code64
.global fpubcdtohex
fpubcdtohex:
    fbld tbyte ptr [rdi]
    fistp qword ptr [rsi]
    ret
