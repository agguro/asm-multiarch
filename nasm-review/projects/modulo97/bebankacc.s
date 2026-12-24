# Source: nasm-archive/projects/modulo97/bebankacc.asm
# description:  Modulo 97 check on Belgian Bankaccount Numbers
.intel_syntax noprefix
.include "projects/modulo97/mod97template.s"

.macro check_number
    mov rdi, rax
    call modulo97.check
.endm

modulo_program "bebankacc", "Belgian bank account number check in pure NASM <http://www.nasm.us>.", 12, "Belgian bank account number"
