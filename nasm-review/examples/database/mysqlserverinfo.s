# Source: nasm-archive/examples/database/mysqlserverinfo.asm
# description:  get mysqlserver version info
.intel_syntax noprefix
.code64
.extern mysql_close
.extern mysql_get_server_info
.extern mysql_error
.extern mysql_init
.extern mysql_real_connect
.extern mysql_server_end
.extern mysql_server_init
.extern exit
.extern printf

.section .bss
__base.bss:
conn:
    .zero 8*(1)
result:
    .zero 8*(1)
row:
    .zero 8*(1)

.section .rodata
__base.rodata:
host:
    .ascii "localhost"
    .byte 0
port:
    .quad 3306
user:
    .quad 1919251317
    .quad 0
password:
    .quad 0x2a2a2a2a2a2a2a2a
    .quad 0

.section .data
__base.data:
strserverinfo:
    .ascii "MySQL server info: %s"
    .byte 10
    .byte 0

.section .text
__base.text:
.global _start
_start:
    xor rdi, rdi
    xor rsi, rsi
    xor rdx, rdx
    call mysql_server_init
    and rax, rax
    jnz done
    xor rdi, rdi
    call mysql_init
    and rax, rax
    jz done
    mov qword ptr [conn], rax
    mov rdi, rax
    push 0
    push 0
    mov r9d, dword ptr [port]
    xor r8,r8
    mov rcx, OFFSET FLAT:password
    mov rdx, OFFSET FLAT:user
    mov rsi, OFFSET FLAT:host
    call mysql_real_connect
    pop rdx
    pop rdx
    xor rax, qword ptr [conn]
    jnz endserver
    mov rdi,[conn]
    call mysql_get_server_info
    mov rsi,rax
    mov rdi, OFFSET FLAT:strserverinfo
    xor rax,rax
    call printf
    mov rdi, qword ptr [conn]
    call mysql_close
endserver:
    call mysql_server_end
done:
    xor rdi,rdi
    call exit
