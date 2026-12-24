# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report the connected server's version using mysql_get_server_info.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
format:
    .asciz  "MySQL server info: %s\n"

    .macro  resolve_operation
    resolve mysql_get_server_info
    .endm
    .macro  perform_operation
    movq    %r12, %rdi
    client_call mysql_get_server_info
    testq   %rax, %rax
    jz      .Lclient_failed
    movq    %rax, %rsi
    leaq    format(%rip), %rdi
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lfailed
    .endm
    .include "../session.inc"
