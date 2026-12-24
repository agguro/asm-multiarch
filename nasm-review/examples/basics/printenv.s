# Source: nasm-archive/examples/basics/printenv.asm
# description: Another Linux printenv program.
.intel_syntax noprefix
.code64
.global _start

.section .bss
__base.bss:
buffer:
    .zero 1*(1)
.equ buffer.length, .-buffer

.section .rodata
__base.rodata:
usage:
    .ascii "Usage: ./printenv [OPTION]... [VARIABLE]..."
    .byte 10
    .ascii "Print the values of the specified environment VARIABLE(s)."
    .byte 10
    .ascii "If no VARIABLE is specified, print name and value pairs for them all."
    .byte 10
    .byte 10
    .ascii "-0, --null     end each output line with 0 byte rather than newline"
    .byte 10
    .ascii "    --help     display this help and exit"
    .byte 10
    .ascii "    --version  output version information and exit"
    .byte 10
.equ usage.length, .-usage
version:
    .ascii "printenv (NASM http://www.nasm.us) 0.01"
    .byte 10
    .ascii "Copyright (C) 2011 Free Software Foundation, Inc."
    .byte 10
    .ascii "License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>."
    .byte 10
    .ascii "This is free software: you are free to change and redistribute it."
    .byte 10
    .ascii "There is NO WARRANTY, to the extent permitted by law."
    .byte 10
    .byte 10
    .ascii "Written by David MacKenzie and Richard Mlynarik."
    .byte 10
    .ascii "NASM version written by Agguro (http://www.linuxnasm.be)."
    .byte 10
.equ version.length, .-version
invalid:
    .ascii "printenv: invalid option '"
.equ invalid.length, .-invalid
option:
    .ascii "'"
    .byte 10
    .ascii "Try `printenv --help` for more information."
    .byte 10
.equ option.length, .-option
endofline:
    .byte 10

.section .text
__base.text:
_start:
    pop rbx
    pop rsi
    cmp rbx,1
    je _start.GetAllVariables
    pop rsi
    mov r15,rsi
    cld
    lodsb
    cmp al,45
    je _start.NoVariable
    dec rsi
    push rsi
    jmp _start.GetVariable
_start.NoVariable:
    lodsb
    cmp al,48
    je _start.IsNull
    cmp al,45
    jne _start.InvalidOption
    lodsq
    rol rax,32
    cmp al,0
    je _start.IsHelpOrNull
    ror rax,24
    cmp al,0
    jne _start.InvalidOption
    ror rax,8
    mov rbx,31084746137298294
    cmp rax,rbx
    je _start.IsVersion
    jmp _start.Exit
_start.IsHelpOrNull:
    rol rax,32
    cmp eax,1886152040
    je _start.IsHelp
    cmp eax,1819047278
    je _start.IsNull
    jmp _start.Exit
_start.IsNull:
    mov byte ptr [endofline],0
    cmp rbx,2
    jne _start.GetVariable
    jmp _start.GetAllVariables
_start.IsHelp:
    mov rsi, OFFSET FLAT:usage
    mov rdx, OFFSET FLAT:usage.length
    call Write
    jmp _start.Exit
_start.IsVersion:
    mov rsi, OFFSET FLAT:version
    mov rdx, OFFSET FLAT:version.length
    call Write
    jmp _start.Exit
_start.InvalidOption:
    mov rsi, OFFSET FLAT:invalid
    mov rdx, OFFSET FLAT:invalid.length
    call Write
    mov rsi,r15
    call PrintVariable
    mov rsi, OFFSET FLAT:option
    mov rdx, OFFSET FLAT:option.length
    call Write
    jmp _start.Exit
_start.GetAllVariables:
    pop rsi
_start.NextVariable:
    pop rsi
    cmp rsi,0
    je _start.Exit
    call PrintVariable
    call PrintVariable.eol
    jmp _start.NextVariable
_start.GetVariable:
    pop rdi
    push rdi
    sub rcx,rcx
    not rcx
    sub rax,rax
    repne scasb
    not rcx
    dec rcx
    pop rdi
    pop rsi
    push rdi
    push rcx
_start.getNV:
    pop rcx
    pop rdi
    pop rsi
    cmp rsi,0
    je _start.Exit
    push rdi
    push rcx
    rep cmpsb
    jne _start.getNV
    inc rsi
    call PrintVariable
    call PrintVariable.eol
_start.Exit:
    xor rdi, rdi
    mov eax, 60
    syscall
PrintVariable:
    cld
PrintVariable.nextByte:
    lodsb
    cmp al,0
    je PrintVariable.done
    mov byte ptr [buffer],al
    push rsi
    push rdi
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.length
    call Write
    pop rdi
    pop rsi
    jmp PrintVariable.nextByte
PrintVariable.done:
    ret
PrintVariable.eol:
    mov al,byte ptr [endofline]
    mov byte ptr [buffer],al
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.length
    call Write
    ret
Write:
    push rsi
    push rdi
    push rcx
    push rax
    mov edi, 1
    mov eax, 1
    syscall
    pop rax
    pop rcx
    pop rdi
    pop rsi
    ret
