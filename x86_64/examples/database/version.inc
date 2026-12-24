# =============================================================================
# Project:      asm-linux-maintenance
# File:         version.inc
# Description:  Query and print a MySQL client version.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../mysql.inc"
    .section .rodata
format:
    .asciz  "MySQL client Version: %s\n"

    .section .text

# Function:     version_report
# Input:        None.
# Output:       eax = 0 on success or 1 for a null result or output failure.
# Clobbers:     Volatile registers and flags.
    .type   version_report, @function
version_report:
    pushq   %rbp
    movq    %rsp, %rbp
    initialize_client
    resolve mysql_get_client_info
    client_call mysql_get_client_info
    testq   %rax, %rax
    jz      .Lbad
    movq    %rax, %rsi
    leaq    format(%rip), %rdi
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
    xorl    %edi, %edi
    call    fflush@PLT
    testl   %eax, %eax
    jz      .Lreturn
.Lbad:
    movl    $1, %eax
.Lreturn:
    popq    %rbp
    ret
    .size   version_report, .-version_report
