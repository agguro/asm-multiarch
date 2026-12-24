# Source: nasm-archive/examples/avx/avxAddArrays/addarrays.asm
# description: add 2 arrays with the aid of AVX instructions
.intel_syntax noprefix
.code64
.global AddArrays
.balign 32

.section .text
__base.text:
AddArrays:
    push rbp
    mov rbp,rsp
    vmovaps ymm0, [rsi]
    vmovaps ymm1, [rdx]
    vaddps ymm2, ymm0,ymm1
    vmovaps [rdi],ymm2
    mov rsp,rbp
    pop rbp
    ret
