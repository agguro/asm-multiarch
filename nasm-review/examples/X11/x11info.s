# Source: nasm-archive/examples/X11/x11info.asm
# description: This is a first attempt to get X11 and nasm to work.
.intel_syntax noprefix
.code64
.extern XOpenDisplay
.extern XDisplayName
.extern XCloseDisplay
.extern printf
.extern exit
.extern puts

.section .data
__base.data:
display_name:
    .quad 0
screen:
    .long 0
depth:
    .long 0
connection:
    .long 0
width:
    .long 0
height:
    .long 0
string1:
    .ascii "The display is %s"
    .byte 10
    .byte 0
string2:
    .ascii "Width : %d"
    .byte 10
    .byte 0
string6:
    .ascii "Height : %d"
    .byte 10
    .byte 0
string3:
    .ascii "Connection number is %d"
    .byte 10
    .byte 0
string4:
    .ascii "You live in prehistoric times"
    .byte 10
    .byte 0
string5:
    .ascii "You have got a coloured monitor with depth of %d"
    .byte 10
    .byte 0

.section .text
__base.text:
.global _start
_start:
    xor edi,edi
    call XOpenDisplay
    mov qword ptr [display_name],rax
    mov rax,qword ptr [display_name]
    mov eax,dword ptr [rax+0xe0]
    mov dword ptr [screen],eax
    mov rax,qword ptr [display_name]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [screen]
    movsxd rdx,edx
    shl rdx,0x7
    add rax,rdx
    mov eax,dword ptr [rax+0x38]
    mov dword ptr [depth],eax
    mov rax,qword ptr [display_name]
    mov eax,dword ptr [rax+0x10]
    mov dword ptr [connection],eax
    mov rax,qword ptr [display_name]
    mov rdi,rax
    call XDisplayName
    mov rsi,rax
    mov edi, OFFSET FLAT:string1
    xor eax,eax
    call printf
    mov rax,qword ptr [display_name]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [screen]
    movsxd rdx,edx
    shl rdx,0x7
    add rax,rdx
    mov eax,dword ptr [rax+0x18]
    mov dword ptr [width],eax
    mov esi,eax
    mov edi, OFFSET FLAT:string2
    xor eax,eax
    call printf
    mov rax,qword ptr [display_name]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [screen]
    movsxd rdx,edx
    shl rdx,0x7
    add rax,rdx
    mov eax,dword ptr [rax+0x1c]
    mov dword ptr [height],eax
    mov esi,eax
    mov edi, OFFSET FLAT:string6
    xor eax,eax
    call printf
    mov eax,dword ptr [connection]
    mov esi,eax
    mov edi, OFFSET FLAT:string3
    xor eax,eax
    call printf
    cmp dword ptr [depth],0x1
    jne showDepth
    mov edi, OFFSET FLAT:string4
    call puts
    jmp closeDisplay
showDepth:
    mov eax,dword ptr [depth]
    mov esi,eax
    mov edi, OFFSET FLAT:string5
    xor eax,eax
    call printf
closeDisplay:
    mov rax,qword ptr [display_name]
    mov rdi,rax
    call XCloseDisplay
    call exit
