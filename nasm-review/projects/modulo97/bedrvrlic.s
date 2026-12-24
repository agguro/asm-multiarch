# Source: nasm-archive/projects/modulo97/bedrvrlic.asm
# description:  Modulo 97 check on Belgian Drivers Licenses
# Belgian drivers license numbers are checked against 97-mod97 of the number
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

modulo_program "bedrvrlic", "Belgian drivers license number check in pure NASM <http://www.nasm.us>.", 10, "Belgian drivers license"
