# Source: nasm-archive/examples/networking/sockettest.asm
# description: Testprogram to connect to localhost:4444 and interact with several server examples.
.intel_syntax noprefix
.code64
.set __field, 0
.equ STRUC_SOCKETADDR_IN, __field
.equ STRUC_SOCKETADDR_IN.sin_family, __field
.set __field, __field + 2*(1)
.equ STRUC_SOCKETADDR_IN.sin_port, __field
.set __field, __field + 2*(1)
.equ STRUC_SOCKETADDR_IN.sin_addr, __field
.set __field, __field + 4*(1)
.equ STRUC_SOCKETADDR_IN.sin_pad, __field
.set __field, __field + 1*(8)
.equ STRUC_SOCKETADDR_IN_size, (__field-STRUC_SOCKETADDR_IN)

.section .text
__base.text:
.set __field, 0
.equ STRUC_TIMESPEC, __field
.equ STRUC_TIMESPEC.tv_sec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMESPEC.tv_nsec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMESPEC_size, (__field-STRUC_TIMESPEC)

.section .text
.set __field, 0
.equ STRUC_TIMEVAL, __field
.equ STRUC_TIMEVAL.tv_sec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEVAL.tv_usec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEVAL_size, (__field-STRUC_TIMEVAL)

.section .text
.set __field, 0
.equ STRUC_TIMEZONE, __field
.equ STRUC_TIMEZONE.tz_minuteswest, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEZONE.tz_dsttime, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEZONE_size, (__field-STRUC_TIMEZONE)

.section .text
.set __field, 0
.equ STRUC_SOCKETADDR_IN, __field
.equ STRUC_SOCKETADDR_IN.sin_family, __field
.set __field, __field + 2*(1)
.equ STRUC_SOCKETADDR_IN.sin_port, __field
.set __field, __field + 2*(1)
.equ STRUC_SOCKETADDR_IN.sin_addr, __field
.set __field, __field + 4*(1)
.equ STRUC_SOCKETADDR_IN.sin_pad, __field
.set __field, __field + 1*(8)
.equ STRUC_SOCKETADDR_IN_size, (__field-STRUC_SOCKETADDR_IN)

.section .text

.section .bss
__base.bss:
fdsocket:
    .zero 8*(1)
heapstart:
    .zero 8*(1)
nbytesread:
    .zero 8*(1)
buffer:
    .zero 1*(2048)

.section .data
__base.data:
sockaddr_in:
__macro19_strucstart:
.if ((STRUC_SOCKETADDR_IN.sin_family-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
    .zero ((STRUC_SOCKETADDR_IN.sin_family-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
.endif
    .short 0
.if ((STRUC_SOCKETADDR_IN.sin_port-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
    .zero ((STRUC_SOCKETADDR_IN.sin_port-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
.endif
    .short 0
.if ((STRUC_SOCKETADDR_IN.sin_addr-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
    .zero ((STRUC_SOCKETADDR_IN.sin_addr-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
.endif
    .long 0
.if ((STRUC_SOCKETADDR_IN.sin_pad-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
    .zero ((STRUC_SOCKETADDR_IN.sin_pad-STRUC_SOCKETADDR_IN)-(.-__macro19_strucstart))
.endif
.if (8)
    .zero (8)
.endif
.if (STRUC_SOCKETADDR_IN_size-(.-__macro19_strucstart))
    .zero (STRUC_SOCKETADDR_IN_size-(.-__macro19_strucstart))
.endif
errormsg:
    .ascii "error"
    .byte 10
.equ errormsg.length, .-errormsg
connected:
    .ascii "Connected"
    .byte 10
.equ connected.length, .-connected
disconnected:
    .byte 10
    .ascii "Connection closed"
    .byte 10
.equ disconnected.length, .-disconnected
ipaddress:
    .byte 127
    .byte 0
    .byte 0
    .byte 1
port:
    .byte 17
    .byte 92
request:
    .ascii "GET /index.php HTTP/1.1"
    .byte 0x0A
    .ascii "User-Agent: curl/7.68.0"
    .byte 0x0A
    .ascii "Host: localhost"
    .byte 0x0A
    .byte 0x0A
    .byte 0x0A
.equ request.length, .-request
time_out:
__macro27_strucstart:
.if ((STRUC_TIMEVAL.tv_sec-STRUC_TIMEVAL)-(.-__macro27_strucstart))
    .zero ((STRUC_TIMEVAL.tv_sec-STRUC_TIMEVAL)-(.-__macro27_strucstart))
.endif
    .quad 1
.if ((STRUC_TIMEVAL.tv_usec-STRUC_TIMEVAL)-(.-__macro27_strucstart))
    .zero ((STRUC_TIMEVAL.tv_usec-STRUC_TIMEVAL)-(.-__macro27_strucstart))
.endif
    .quad 0
.if (STRUC_TIMEVAL_size-(.-__macro27_strucstart))
    .zero (STRUC_TIMEVAL_size-(.-__macro27_strucstart))
.endif

.section .text
.global _start
_start:
    xor rdi, rdi
    mov eax, 12
    syscall
    and rax,rax
    js error
    mov qword ptr [heapstart],rax
_start.repeat:
    add rax, 4096
    mov rdi, rax
    mov eax, 12
    syscall
    xor rax, rdi
    jnz error
    xor rdx, rdx
    mov esi, 1
    mov edi, 2
    mov eax, 41
    syscall
    and rax,rax
    js error
    mov qword ptr [fdsocket],rax
    mov word ptr [sockaddr_in + STRUC_SOCKETADDR_IN.sin_family],2
    mov ax,word ptr [port]
    mov word ptr [sockaddr_in + STRUC_SOCKETADDR_IN.sin_port],ax
    mov eax,dword ptr [ipaddress]
    mov dword ptr [sockaddr_in + STRUC_SOCKETADDR_IN.sin_addr],eax
    mov r8, OFFSET FLAT:time_out+STRUC_TIMEVAL_size
    mov r10, OFFSET FLAT:time_out
    mov edx, 20
    mov esi, 1
    mov rdi, qword ptr [fdsocket]
    mov eax, 54
    syscall
    mov rdx, OFFSET FLAT:STRUC_SOCKETADDR_IN_size
    mov rsi, OFFSET FLAT:sockaddr_in
    mov rdi, qword ptr [fdsocket]
    mov eax, 42
    syscall
    and rax,rax
    js error
    mov rdx, OFFSET FLAT:connected.length
    mov rsi, OFFSET FLAT:connected
    mov edi, 1
    mov eax, 1
    syscall
    xor r9, r9
    xor r8, r8
    xor r10, r10
    mov rdx, OFFSET FLAT:request.length
    mov rsi, OFFSET FLAT:request
    mov rdi, qword ptr [fdsocket]
    mov eax, 44
    syscall
    and rax,rax
    js error
    mov r15,qword ptr [heapstart]
    jmp _start.get_reply
_start.get_reply:
    xor r9, r9
    xor r8, r8
    xor r10, r10
    mov edx, 4096
    mov rsi, r15
    mov rdi, qword ptr [fdsocket]
    mov eax, 45
    syscall
    and rax, rax
    jz _start.close_socket
    js _start.close_socket
    mov rdx, rax
    mov rsi, r15
    mov edi, 1
    mov eax, 1
    syscall
    jmp _start.get_reply
_start.close_socket:
    mov rdi, qword ptr [fdsocket]
    mov eax, 3
    syscall
    mov rdx, OFFSET FLAT:disconnected.length
    mov rsi, OFFSET FLAT:disconnected
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
error:
    mov rdx, OFFSET FLAT:errormsg.length
    mov rsi, OFFSET FLAT:errormsg
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 60
    syscall
