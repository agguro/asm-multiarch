# Source: nasm-archive/examples/basics/arguments.asm
# description: Read the number of arguments and if any write it to stdout.
.intel_syntax noprefix
.code64
.global _start
.equ crlf, 10

.section .bss
__base.bss:
buffer:
    .zero 1*(20)

.section .rodata
__base.rodata:
msgArgc:
    .ascii "argc        : "
    .byte 0
msgProg:
    .ascii "Programname : "
    .byte 0
msgArgv:
    .ascii "argv[]      : "
    .byte 0

.section .text
__base.text:
_start:
    mov rsi, OFFSET FLAT:msgArgc
    call Write.string
    pop rax
    dec rax
    mov rcx, rax
    call Convert
    call Write.string
    mov al, OFFSET FLAT:crlf
    call Write.char
    mov rsi, OFFSET FLAT:msgProg
    call Write.string
    pop rsi
    call Write.string
    mov al, OFFSET FLAT:crlf
    call Write.char
    mov rsi, OFFSET FLAT:msgArgv
    call Write.string
    cmp rcx, 0
    je _start.endOfArgs
_start.nextArg:
    pop rsi
    call Write.string
    cmp rcx,1
    je _start.endOfArgs
    mov al,32
    call Write.char
_start.noSpace:
    loop _start.nextArg
_start.endOfArgs:
    mov al, OFFSET FLAT:crlf
    call Write.char
Exit:
    xor rdi, rdi
    mov eax, 60
    syscall
Write:
Write.string:
    cld
    lodsb
    and al,al
    je Write.done
    call Write.char
    jmp Write.string
Write.char:
    push rsi
    push rcx
    mov rsi, OFFSET FLAT:buffer
    mov byte ptr [buffer],al
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    xor rdx, 1
    jnz Write.done
    mov byte ptr [rsi],0
    pop rcx
    pop rsi
Write.done:
    ret
Convert:
    mov rsi, OFFSET FLAT:buffer+19
    mov rbx,10
Convert.repeat:
    xor rdx,rdx
    div rbx
    or dl,0x30
    mov byte ptr [rsi],dl
    and rax, rax
    je Convert.done
    dec rsi
    jmp Convert.repeat
Convert.done:
    ret
