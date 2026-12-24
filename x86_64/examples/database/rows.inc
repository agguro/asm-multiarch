# =============================================================================
# Project:      asm-linux-maintenance
# File:         rows.inc
# Description:  Stream a single text column from an unbuffered result.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lnewline:
    .byte   10
.Lnull_text:
    .asciz  "NULL"

    .macro  resolve_operation
    resolve mysql_query
    resolve mysql_errno
    resolve mysql_use_result
    resolve mysql_fetch_row
    resolve mysql_free_result
    .endm

# Input:        r12 = connection, query = zero-terminated SQL text.
# Output:       Branch to session cleanup with success or failure.
# Clobbers:     r13 = result, r14 = field, r15d = status, volatile registers.
    .macro  perform_operation
    movq    %r12, %rdi
    leaq    query(%rip), %rsi
    client_call mysql_query
    movl    %eax, %r15d
    movq    %r12, %rdi
    client_call mysql_errno
    orl     %r15d, %eax
    jnz     .Lclient_failed
    movq    %r12, %rdi
    client_call mysql_use_result
    testq   %rax, %rax
    jz      .Lclient_failed
    movq    %rax, %r13
.Lnext_row:
    movq    %r13, %rdi
    client_call mysql_fetch_row
    testq   %rax, %rax
    jz      .Lno_row

# The library owns the field. Write the newline separately to keep the NUL.
    movq    (%rax), %r14
    testq   %r14, %r14
    leaq    .Lnull_text(%rip), %rdi
    cmovzq  %rdi, %r14
    movq    %r14, %rdi
    call    strlen@PLT
    movq    %rax, %rdx
    movq    %r14, %rsi
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lwrite_error
    leaq    .Lnewline(%rip), %rsi
    movl    $1, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    jns     .Lnext_row
.Lwrite_error:
    movq    %r13, %rdi
    client_call mysql_free_result
    jmp     .Lfailed
.Lno_row:
    movq    %r12, %rdi
    client_call mysql_errno
    movl    %eax, %r15d
    testl   %eax, %eax
    jz      .Lfree
    movq    %r12, %rdi
    client_call mysql_error
    movq    %rax, %rdx
    leaq    .Lerror(%rip), %rsi
    movl    $2, %edi
    xorl    %eax, %eax
    call    dprintf@PLT
.Lfree:
    movq    %r13, %rdi
    client_call mysql_free_result
    testl   %r15d, %r15d
    jnz     .Lfailed
    .endm
    .include "../session.inc"
