# Source: nasm-archive/projects/modulo97/mod97template.asm
# description:
# description:
.macro modulo_program command, purpose, length, title
.code64
.extern modulo97.calculate
.extern modulo97.check
.extern modulo97.checkLength
.extern modulo97.parseNumber

.section .data
__base.data:
Message:
Message.usage:
    .ascii "\command"
    .ascii "2012 - agguro <https://agguro.be>."
    .byte 10
    .ascii "\purpose"
    .byte 10
    .ascii "This is free software and you are free to redistribute under <http://www.gnu.org/licenses/> conditions."
    .byte 10
    .ascii "usage: "
    .ascii "\command"
    .ascii " n (where n = "
    .ascii "\length"
    .ascii " digit "
    .ascii "\title"
    .ascii ".)"
    .byte 10
.equ Message.usagelength, .-Message.usage
Message.illegalnumber:
    .ascii "il"
Message.legalnumber:
    .ascii "legal number"
    .byte 10
.equ Message.legalnumberlength, .-Message.legalnumber
.equ Message.illegalnumberlength, Message.legalnumberlength + 2

.section .text
__base.text:
.global _start
_start:
    pop rax
    cmp rax, 2
    jne _start.usage
    pop rax
    pop rsi
    mov rdi, \length
    call modulo97.checkLength
    jc _start.illegalnumber
    call modulo97.parseNumber
    jc _start.illegalnumber
    check_number
    jc _start.illegalnumber
    mov rsi, OFFSET FLAT:Message.legalnumber
    mov rdx, OFFSET FLAT:Message.legalnumberlength
    jmp _start.printmessage
_start.illegalnumber:
    mov rsi, OFFSET FLAT:Message.illegalnumber
    mov rdx, OFFSET FLAT:Message.illegalnumberlength
    jmp _start.printmessage
_start.usage:
    mov rsi, OFFSET FLAT:Message.usage
    mov rdx, OFFSET FLAT:Message.usagelength
_start.printmessage:
    call Write
    xor rdi, rdi
    mov eax, 60
    syscall
Write:
    mov edi, 1
    mov eax, 1
    syscall
    ret
.endm
