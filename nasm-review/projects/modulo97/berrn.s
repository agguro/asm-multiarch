# Source: nasm-archive/projects/modulo97/berrn.asm
# description:  Modulo 97 check on Belgian Rijksregister Numbers
.intel_syntax noprefix
.include "projects/modulo97/mod97template.s"

.macro check_number
    xor r9, r9
    mov r8, rax
_start.retest:
    xor rdx, rdx
    mov rbx, 100
    div rbx
    and r9, r9
    jz _start.before2000
    add rax, 2000000000
_start.before2000:
    mov rcx, 97
    sub rcx, rdx
    xor rdx, rdx
    mul rbx
    add rax, rcx
    mov rdi, rax
    call modulo97.check
    jnc _start.legaldone
    and r9, r9
    jnz _start.illegaldone
    mov rax, r8
    inc r9
    jmp _start.retest
_start.illegaldone:
    stc
_start.legaldone:
.endm

modulo_program "berrn", "Belgian Rijksregister number check in pure NASM <http://www.nasm.us>.", 11, "Belgian Rijksregister Number"
