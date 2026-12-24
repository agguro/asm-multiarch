# Source: nasm-archive/examples/database/mysqlclientinfo.asm
# description: display MySQL Client version
.intel_syntax noprefix
.code64
.extern mysql_get_client_info
.extern printf
.extern exit

.section .rodata
__base.rodata:
text:
    .ascii "MySQL client Version: %s"
    .byte 10
    .byte 0

.section .text
__base.text:
.global _start
_start:
    call mysql_get_client_info
    mov rsi, rax
    mov rdi, OFFSET FLAT:text
    xor rax, rax
    call printf
    xor rdi, rdi
    call exit
