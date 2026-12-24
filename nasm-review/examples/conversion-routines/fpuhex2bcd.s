# Source: nasm-archive/examples/conversion-routines/fpuhex2bcd.asm
# description: conversion from hexadecimal to bcd using the fpu.
.intel_syntax noprefix
.code64
.global fpuhextobcd
fpuhextobcd:
    fild qword ptr [rdi]
    fbstp tbyte ptr [rsi]
    ret
