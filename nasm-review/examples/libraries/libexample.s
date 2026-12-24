# Source: nasm-archive/examples/libraries/libexample.asm
# description: test file for shared (libshared.so) and static (libstatic.a) library
.intel_syntax noprefix
.code64
.extern getversion
.extern getversionstring1
.extern getversionstring2
.extern printversionstring1
.extern printversionstring2
.extern versionstring1
.extern writestring
.global _start

.section .bss
__base.bss:

.section .data
__base.data:
version:
    .quad versionstring1

.section .text
__base.text:
_start:
    call writestring
    call getversion
    call getversionstring1
    call getversionstring2
    call printversionstring1
    call printversionstring2
    xor rdi, rdi
    mov eax, 60
    syscall
