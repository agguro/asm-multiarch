# =============================================================================
# Project:      asm-linux-maintenance
# File:         session.inc
# Description:  Manage one local MySQL session and unwind acquired resources.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../mysql.inc"
    .section .rodata
.Loption:
    .asciz  "--local"
.Lhost:
    .asciz  "localhost"
.Laccount:
    .asciz  "asm_fixture"
.Lempty:
    .asciz  ""
.Lsocket:
    .asciz  "./mysql.sock"
.Lusage:
    .asciz  "Use --local only in a disposable fixture directory.\n"
.Llibrary:
    .asciz  "MySQL library could not be initialized\n"
.Lobject:
    .asciz  "MySQL init object failed\n"
.Lerror:
    .asciz  "MySQL error: %s\n"

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lhelp
    movq    16(%rsp), %rdi
    leaq    .Loption(%rip), %rsi
    call    strcmp@PLT
    testl   %eax, %eax
    jne     .Lhelp
    initialize_client
    resolve mysql_server_init
    resolve mysql_init
    resolve mysql_real_connect
    resolve mysql_error
    resolve mysql_close
    resolve mysql_server_end
    resolve_operation

    xorl    %edi, %edi
    xorl    %esi, %esi
    xorl    %edx, %edx
    client_call mysql_server_init
    testl   %eax, %eax
    jnz     .Linit_failed
    xorl    %edi, %edi
    client_call mysql_init
    testq   %rax, %rax
    jz      .Lobject_failed
    movq    %rax, %r12                  # Connection survives all client calls.
    pushq   $0                          # Flags and Unix socket are arguments 8 and 7.
    leaq    .Lsocket(%rip), %rax
    pushq   %rax
    movq    %r12, %rdi
    leaq    .Lhost(%rip), %rsi
    leaq    .Laccount(%rip), %rdx
    leaq    .Lempty(%rip), %rcx
    .ifdef  query
    leaq    .Laccount(%rip), %r8
    .else
    xorl    %r8d, %r8d
    .endif
    movl    $3306, %r9d
    client_call mysql_real_connect
    addq    $16, %rsp
    cmpq    %r12, %rax
    jne     .Lclient_failed
    perform_operation
.Lflush:
    xorl    %edi, %edi
    call    fflush@PLT
    testl   %eax, %eax
    setne   %bl
    movzbl  %bl, %ebx
    jmp     .Lclose

.Lclient_failed:
    movq    %r12, %rdi
    client_call mysql_error
    movq    %rax, %rdx
    leaq    .Lerror(%rip), %rsi
    movl    $2, %edi
    xorl    %eax, %eax
    call    dprintf@PLT
.Lfailed:
    movl    $1, %ebx
.Lclose:
    movq    %r12, %rdi
    client_call mysql_close
.Lend:
    client_call mysql_server_end
    movl    %ebx, %edi
    call    exit@PLT

.Lobject_failed:
    leaq    .Lobject(%rip), %rsi
    movl    $2, %edi
    xorl    %eax, %eax
    call    dprintf@PLT
    movl    $1, %ebx
    jmp     .Lend
.Lhelp:
    leaq    .Lusage(%rip), %rsi
    movl    $2, %ebx
    jmp     .Ldiagnose
.Linit_failed:
    leaq    .Llibrary(%rip), %rsi
    movl    $1, %ebx
.Ldiagnose:
    movl    $2, %edi
    xorl    %eax, %eax
    call    dprintf@PLT
    movl    %ebx, %edi
    call    exit@PLT
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
