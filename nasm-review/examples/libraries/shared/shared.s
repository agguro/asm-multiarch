# Source: nasm-archive/examples/libraries/shared/shared.asm
# description: A "simple" shared library to use with hello.asm
.intel_syntax noprefix
.code64
.extern _GLOBAL_OFFSET_TABLE_
.extern printf
.extern glib_major_version
.global getversion
.global getversionstring1
.global getversionstring2
.global printversionstring1
.global printversionstring2
.global versionstring1

.section .data
__base.data:
versionstring1:
    .ascii "sharedlib version 1.0.0.0 by agguro residing in .data section of program"
    .byte 10
    .byte 0
.equ versionstring1.len, .-versionstring1
major_version:
    .quad glib_major_version

.section .rodata
__base.rodata:
versionnr:
    .short 1
    .short 0
    .short 0
    .short 0
.equ versionnr.len, .-versionnr
versionstring2:
    .ascii "sharedlib version 1.0.0.0 by agguro residing in .rodata section of library"
    .byte 10
    .byte 0
.equ versionstring2.len, .-versionstring2
shortversion:
    .quad 1

.section .text
__base.text:
_start:
_start.localproc:
    lea rax,[rip+major_version]
    mov rax,[rax]
    ret
.global getversion
getversion:
    push rbp
    mov rbp,rsp
    push rbx
    lea rax,[rip+major_version]
    mov rax,[rax]
    mov rax,[rax]
    mov rax,qword ptr [rip+glib_major_version@GOTPCREL]
    mov rax,[rax]
    mov rbx,[rbp-8]
    mov rsp,rbp
    pop rbp
    ret
.global getversionstring1
getversionstring1:
    push rbp
    mov rbp,rsp
    push rbx
    mov rax,[rip+versionstring1@GOTPCREL]
    mov rbx,[rbp-8]
    mov rsp,rbp
    pop rbp
    ret
.global printversionstring1
printversionstring1:
    push rbp
    mov rbp,rsp
    push rbx
    mov rdi,[rip+versionstring1@GOTPCREL]
    xor rax,rax
    call printf@PLT
    mov rbx,[rbp-8]
    mov rsp,rbp
    pop rbp
    ret
.global getversionstring2
getversionstring2:
    push rbp
    mov rbp,rsp
    push rbx
    lea rax,[rip+versionstring2]
    mov rbx,[rbp-8]
    mov rsp,rbp
    pop rbp
    ret
.global printversionstring2
printversionstring2:
    push rbp
    mov rbp,rsp
    push rbx
    lea rdi,[rip+versionstring2]
    xor rax,rax
    call printf@PLT
    mov rbx,[rbp-8]
    mov rsp,rbp
    pop rbp
    ret
