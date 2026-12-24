# Source: nasm-archive/examples/interprocess-communication/exeapp4.asm
# description: Demonstration on how to execute a program / shell script from within an assembler program.
.intel_syntax noprefix
.code64

.section .data
__base.data:
filename:
    .ascii "/usr/bin/"
    .ascii "firefox"
    .byte 0
.equ filename.len, .-filename
command:
    .ascii "firefox"
    .ascii " -new-tab"
    .byte 0
argv1:
    .ascii "https://www.linuxnasm.be"
    .byte 0
envp1:
    .ascii "DISPLAY=:0"
    .byte 0
envp2:
    .ascii "PATH=/usr/bin"
    .byte 0
argvPtr:
    .quad command
    .quad argv1
    .quad 0
envPtr:
    .quad envp1
    .quad envp2
    .quad 0
forkerror:
    .ascii "fork error"
    .byte 10
.equ forkerror.len, .-forkerror
execveerror:
    .ascii "execve error(not expected)"
    .byte 10
.equ execveerror.len, .-execveerror
wait4error:
    .ascii "wait4 error"
    .byte 10
.equ wait4error.len, .-wait4error

.section .text
__base.text:
.global _start
_start:
    mov eax, 57
    syscall
    and rax,rax
    jns _start.continue
    mov rdx, OFFSET FLAT:forkerror.len
    mov rsi, OFFSET FLAT:forkerror
    mov edi, 2
    mov eax, 1
    syscall
    jmp _start.exit
_start.continue:
    jz _start.runchild
    xor r10, r10
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
    jns _start.exit
    mov rdx, OFFSET FLAT:wait4error.len
    mov rsi, OFFSET FLAT:wait4error
    mov edi, 2
    mov eax, 1
    syscall
    jmp _start.exit
_start.runchild:
    mov rdx, OFFSET FLAT:envPtr
    mov rsi, OFFSET FLAT:argvPtr
    mov rdi, OFFSET FLAT:filename
    mov eax, 59
    syscall
    jns _start.exit
    mov rdx, OFFSET FLAT:execveerror.len
    mov rsi, OFFSET FLAT:execveerror
    mov edi, 2
    mov eax, 1
    syscall
_start.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
