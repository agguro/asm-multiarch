# =============================================================================
# Project:      asm-linux-maintenance
# File:         local.s
# Description:  Local IPv4 stream connections for isolated examples.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     local_address
# Input:        rdi = decimal port string, rsi = 16 writable bytes.
# Output:       eax = 0 and sockaddr_in for 127.0.0.1, or -EINVAL.
# Clobbers:     rax, rcx, rdx, rdi and flags.
    .global local_address
    .type   local_address, @function
local_address:
    xorl    %eax, %eax
    movl    $5, %ecx
.Ldigit:
    movzbl  (%rdi), %edx
    testb   %dl, %dl
    jz      .Lport
    decl    %ecx
    js      .Lbad
    subl    $48, %edx
    cmpl    $9, %edx
    ja      .Lbad
    imull   $10, %eax, %eax
    addl    %edx, %eax
    incq    %rdi
    jmp     .Ldigit
.Lport:
    cmpl    $1024, %eax
    jb      .Lbad
    cmpl    $65535, %eax
    ja      .Lbad
    xchgb   %al, %ah
    movw    $2, (%rsi)
    movw    %ax, 2(%rsi)
    movl    $0x0100007f, 4(%rsi)
    movq    $0, 8(%rsi)
    xorl    %eax, %eax
    ret
.Lbad:
    movl    $-22, %eax
    ret
    .size   local_address, .-local_address

# Function:     local_connect
# Input:        rdi = terminated port text (1024..65535).
# Output:       rax = owned connected socket or negative errno.
# Clobbers:     Volatile registers and flags.
    .global local_connect
    .type   local_connect, @function
local_connect:
    subq    $24, %rsp
    movq    %rsp, %rsi
    call    local_address
    cltq
    testq   %rax, %rax
    js      .Lreturn
    movl    $41, %eax                   # socket(AF_INET, SOCK_STREAM, 0)
    movl    $2, %edi
    movl    $1, %esi
    xorl    %edx, %edx
    syscall
    testq   %rax, %rax
    js      .Lreturn
    movq    %rax, %rdi
    movq    %rsp, %rsi
    movl    $16, %edx
    movl    $42, %eax                   # connect
    syscall
    testq   %rax, %rax
    js      .Lclose
    movq    %rdi, %rax
    jmp     .Lreturn
.Lclose:
    movq    %rax, %r8
    movl    $3, %eax
    syscall
    movq    %r8, %rax
.Lreturn:
    addq    $24, %rsp
    ret
    .size   local_connect, .-local_connect

# Function:     send_request
# Input:        edi = connected socket, rsi = bytes, rdx = count.
# Output:       rax = 0 on full transfer or negative errno.
# Clobbers:     Volatile registers and flags.
    .global send_request
    .type   send_request, @function
send_request:
    movl    $0x4000, %r10d              # MSG_NOSIGNAL belongs in r10.
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
.Lsend:
    xorl    %eax, %eax
    testq   %rdx, %rdx
    jz      .Lsent
    movl    $44, %eax
    syscall
    cmpq    $-4, %rax
    je      .Lsend
    testq   %rax, %rax
    js      .Lsent
    jz      .Lstalled
    addq    %rax, %rsi
    subq    %rax, %rdx
    jmp     .Lsend
.Lstalled:
    movq    $-5, %rax
.Lsent:
    ret
    .size   send_request, .-send_request

    .section .note.GNU-stack,"",@progbits
