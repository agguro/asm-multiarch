# Source: nasm-archive/examples/database/mysqluuid.asm
# description: As an alternative for the uuid example, we can get a uuid from mysql server.
.intel_syntax noprefix
.code64
.extern mysql_close
.extern mysql_errno
.extern mysql_error
.extern mysql_fetch_row
.extern mysql_free_result
.extern mysql_init
.extern mysql_query
.extern mysql_real_connect
.extern mysql_server_end
.extern mysql_server_init
.extern mysql_use_result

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
database:
    .ascii "database"
    .byte 0
socket:
    .quad 0
clientflag:
    .quad 0

.section .data
__base.data:
strserverinit:
    .ascii "MySQL library could not be initialized"
    .byte 10
.equ strserverinit.len, .-strserverinit
strobjinit:
    .ascii "MySQL init object failed"
    .byte 10
.equ strobjinit.len, .-strobjinit
strresult:
    .ascii "MySQL result error"
    .byte 10
.equ strresult.len, .-strresult
strfetchrow:
    .ascii "MySQL fetch row error"
    .byte 10
.equ strfetchrow.len, .-strfetchrow
query:
    .ascii "select uuid()"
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
    jnz errserverinit
    xor rdi, rdi
    call mysql_init
    and rax, rax
    jz errobjinit
    mov qword ptr [conn], rax
    mov rdi, rax
    push 0
    push 0
    mov r9d, dword ptr [port]
    mov r8, OFFSET FLAT:database
    mov rcx, OFFSET FLAT:password
    mov rdx, OFFSET FLAT:user
    mov rsi, OFFSET FLAT:host
    call mysql_real_connect
    pop rdx
    pop rdx
    sub rax, qword ptr [conn]
    and rax, rax
    jnz errconnect
    mov rsi, OFFSET FLAT:query
    mov rdi, qword ptr [conn]
    call mysql_query
    mov rdi, qword ptr [conn]
    call mysql_errno
    and rax, rax
    jnz errerror
    mov rdi, qword ptr [conn]
    call mysql_use_result
    and rax, rax
    jz errresult
    mov qword ptr [result], rax
nextrecord:
    mov rdi, qword ptr [result]
    call mysql_fetch_row
    and rax, rax
    jz norows
    cmp rax, 2000
    je errerror
    cmp rax, 2013
    je errerror
    mov qword ptr [row], rax
    mov rsi, [rax]
    mov rdi, rsi
    call stringlength
    mov rdx, rax
    add rax, rsi
    inc rdx
    mov byte ptr [rax], 0x0A
    call string2stdout
    jmp nextrecord
norows:
    mov rdi, qword ptr [conn]
    call mysql_errno
    and rax, rax
    jnz errerror
    mov rdi, qword ptr [result]
    call mysql_free_result
closeconnection:
    mov rdi, qword ptr [conn]
    call mysql_close
endserver:
    call mysql_server_end
exit:
    xor rdi, rdi
    mov eax, 60
    syscall
errserverinit:
    mov rsi, OFFSET FLAT:strserverinit
    mov rdx, OFFSET FLAT:strserverinit.len
    call string2stderr
    jmp exit
errobjinit:
    mov rsi, OFFSET FLAT:strobjinit
    mov rdx, OFFSET FLAT:strobjinit.len
    call string2stderr
    jmp endserver
errconnect:
    push  OFFSET FLAT:endserver
    jmp errerror.__at_1
errerror:
    push  OFFSET FLAT:closeconnection
errerror.__at_1:
    mov rdi, qword ptr [conn]
    call mysql_error
    mov rsi, rax
    mov rdi, rax
    call stringlength
    mov rdx, rax
    inc rdx
    add rax, rsi
    mov byte ptr [rax], 0x0A
    call string2stderr
    ret
errresult:
    mov rsi, OFFSET FLAT:strresult
    mov rdx, OFFSET FLAT:strresult.len
    call string2stderr
    jmp closeconnection
errfetchrow:
    mov rsi, OFFSET FLAT:strfetchrow
    mov rdx, OFFSET FLAT:strfetchrow.len
    call string2stderr
    jmp closeconnection
string2stderr:
    push rcx
    push r11
    mov rdi, 2
    jmp _syscallwrite
string2stdout:
    push rcx
    push r11
    mov rdi, 1
_syscallwrite:
    mov eax, 1
    syscall
    pop r11
    pop rcx
    ret
stringlength:
    xor rcx, rcx
    dec rcx
    xor rax, rax
    repne scasb
    neg rcx
    dec rcx
    dec rcx
    and rcx, rcx
    mov rax, rcx
    ret
