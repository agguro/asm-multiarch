# Source: nasm-archive/projects/modulo97/beidcard.asm
# description:  Modulo 97 check on Belgian ID card Numbers
.intel_syntax noprefix
.include "projects/modulo97/mod97template.s"

.macro check_number
    mov rdi, rax
    call modulo97.check
.endm

modulo_program "beid", "Belgian ID card number check in pure NASM <http://www.nasm.us>.", 12, "Belgian ID card"
