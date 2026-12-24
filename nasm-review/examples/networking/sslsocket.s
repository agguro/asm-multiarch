# Source: nasm-archive/examples/networking/sslsocket.asm
# description:   this program is a convertion to assembly language of a C program from the internet.  I forgot the origin.
.intel_syntax noprefix
.code64
.set __field, 0
.equ STAT_STRUC, __field
.equ STAT_STRUC.st_dev, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ino, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_nlink, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mod, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_uid, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_gid, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_rdev, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._pad1, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_size, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_blksize, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC._pad2, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_blocks, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_atime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_atime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mtime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mtime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ctime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ctime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused1, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused2, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused3, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC_size, (__field-STAT_STRUC)

.section .text
__base.text:
.extern OPENSSL_init_ssl
.extern BIO_read
.extern TLS_client_method
.extern SSL_CTX_new
.extern BIO_new_ssl_connect
.extern BIO_free_all
.extern SSL_CTX_free
.global _start

.section .bss
__base.bss:
ctx:
    .zero 8*(1)
bio:
    .zero 8*(1)
file_fd:
    .zero 8*(1)
buf:
    .zero 1*(1024)
.equ buf.len, .-buf

.section .data
__base.data:

.section .rodata
__base.rodata:
host:
    .ascii "linuxnasm.be:443"
    .byte 0
request:
    .ascii "GET / HTTP/1.1"
    .byte 0x0D
    .byte 0x0A
    .ascii "Host: "
    .ascii "linuxnasm.be:443"
    .byte 0x0D
    .byte 0x0A
    .ascii "Connection: close"
    .byte 0x0D
    .byte 0x0A
    .byte 0x0D
    .byte 0x0A
.equ request.len, .-request
msg_ctx_null:
    .ascii "The creation of a new SSL_CTX object failed."
    .byte 0x0A
.equ msg_ctx_null.len, .-msg_ctx_null
msg_ssl_uninitialized:
    .ascii "SSL initialization failed."
    .byte 0x0A
.equ msg_ssl_uninitialized.len, .-msg_ssl_uninitialized
filename:
    .ascii "response.txt"
    .byte 0
error_msg_file_creation:
    .ascii "cannot create a file"
    .byte 0x0A
.equ error_msg_file_creation.len, .-error_msg_file_creation
msg_connection_failed:
    .ascii "cannot connect to host"
    .byte 0x0A
.equ msg_connection_failed.len, .-msg_connection_failed
msg_request_failed:
    .ascii "Failed request"
    .byte 0x0A
.equ msg_request_failed.len, .-msg_request_failed

.section .text
_start:
    mov edx, 00400 | 00200 | (00400 >> 3) | (00200 >> 3)
    mov esi, 2 | 64
    mov rdi, OFFSET FLAT:filename
    mov eax, 2
    syscall
    test rax,rax
    js file_creation_error
    mov qword ptr [file_fd],rax
    xor rdi,rdi
    xor rsi,rsi
    call OPENSSL_init_ssl
    test rax,rax
    jz ssl_uninitialized_error
    call TLS_client_method
    mov rdi,rax
    call SSL_CTX_new
    mov qword ptr [ctx],rax
    test rax,rax
    jz ctx_null_error
    mov rdi,qword ptr [ctx]
    call BIO_new_ssl_connect
    mov qword ptr [bio],rax
    mov rcx, OFFSET FLAT:host
    xor rdx,rdx
    mov rsi,0x64
    mov rdi,qword ptr [bio]
.extern BIO_ctrl
    call BIO_ctrl
    xor rcx,rcx
    xor rdx,rdx
    mov rsi,0x65
    mov rdi,qword ptr [bio]
    call BIO_ctrl
    test rax,rax
    setle al
    test al,al
    jnz connection_failed_error
    mov rdx, OFFSET FLAT:request.len
    mov rsi, OFFSET FLAT:request
    mov rdi,qword ptr [bio]
.extern BIO_write
    call BIO_write
    test eax,eax
    setle al
    test al,al
    jnz request_failed_error
    jmp get_response
get_chunk:
    test rax,rax
    jle done
    mov rdx, rax
    mov rsi, OFFSET FLAT:buf
    mov rdi, qword ptr [file_fd]
    mov eax, 1
    syscall
get_response:
    mov rdx, OFFSET FLAT:buf.len
    mov rsi, OFFSET FLAT:buf
    mov rdi,qword ptr [bio]
    call BIO_read
    jmp get_chunk
done:
    mov rdi,qword ptr [bio]
    call BIO_free_all
    mov rdi,qword ptr [ctx]
    call SSL_CTX_free
    xor rdi,rdi
    jmp exit
connection_failed_error:
    mov rsi, OFFSET FLAT:msg_connection_failed
    mov rdx, OFFSET FLAT:msg_connection_failed.len
    jmp write
request_failed_error:
    mov rsi, OFFSET FLAT:msg_request_failed
    mov rdx, OFFSET FLAT:msg_request_failed.len
    jmp write
ctx_null_error:
    mov rsi, OFFSET FLAT:msg_ctx_null
    mov rdx, OFFSET FLAT:msg_ctx_null.len
    jmp write
ssl_uninitialized_error:
    mov rsi, OFFSET FLAT:msg_ssl_uninitialized
    mov rdx, OFFSET FLAT:msg_ssl_uninitialized.len
    jmp write
file_creation_error:
    mov rsi, OFFSET FLAT:error_msg_file_creation
    mov rdx, OFFSET FLAT:error_msg_file_creation.len
write:
    mov edi, 1
    mov eax, 1
    syscall
exit:
    xor rdi, rdi
    mov eax, 60
    syscall
