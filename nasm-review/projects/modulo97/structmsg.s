# Source: nasm-archive/projects/modulo97/structmsg.asm
# description:  Modulo 97 check on Structured messages
.intel_syntax noprefix
.include "projects/modulo97/mod97template.s"

.macro check_number
    mov rdi, rax
    call modulo97.check
.endm

modulo_program "structmsg", "Structured message check in pure NASM <http://www.nasm.us>.", 12, "Structured message"
