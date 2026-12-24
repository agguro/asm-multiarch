# Source: nasm-archive/projects/modulo97/besiscard.asm
# description:  Modulo 97 check on Belgian SIS card Numbers
.intel_syntax noprefix
.include "projects/modulo97/mod97template.s"

.macro check_number
    mov rdi, rax
    call modulo97.check
.endm

modulo_program "besiscard", "Belgian SIS card Number check in pure NASM <http://www.nasm.us>.", 10, "Belgian SIS card Number"
