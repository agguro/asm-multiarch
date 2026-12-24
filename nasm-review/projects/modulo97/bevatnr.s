# Source: nasm-archive/projects/modulo97/bevatnr.asm
# description:  Modulo 97 check on Belgian VAT Numbers
.intel_syntax noprefix
.include "projects/modulo97/mod97template.s"

.macro check_number
    xor rdx, rdx
    mov rbx, 100
    div rbx
    mov rcx, 97
    sub rcx, rdx
    xor rdx, rdx
    mul rbx
    add rax, rcx
    mov rdi, rax
    call modulo97.check
.endm

modulo_program "bevatnr", "Belgian VAT Number check in pure NASM <http://www.nasm.us>.", 10, "Belgian VAT Number"
