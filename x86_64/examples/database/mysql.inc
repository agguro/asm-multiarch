# =============================================================================
# Project:      asm-linux-maintenance
# File:         mysql.inc
# Description:  Select direct or runtime binding for MySQL client calls.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .ifndef direct
    .section .rodata
.Lnames:
    .asciz  "libmysqlclient.so"
    .asciz  "libmysqlclient.so.24"
    .asciz  "libmysqlclient.so.21"
    .asciz  "libmariadb.so.3"
    .byte   0
.Lmissing:
    .ascii  "MySQL client library or required function unavailable.\n"
    .equ    missing_len, .-.Lmissing

    .section .bss
    .balign 8
.Lclient:
    .skip   8

    .section .text

# Function:     open_client
# Input:        None. Called once at startup with the SysV stack alignment.
# Output:       Keep the first available handle until exit. Exit 1 on failure.
# Clobbers:     Volatile registers and flags.
    .type   open_client, @function
open_client:
    pushq   %rbx
    leaq    .Lnames(%rip), %rbx
.Ltry:
    movq    %rbx, %rdi
    movl    $2, %esi                    # RTLD_NOW, local visibility
    call    dlopen@PLT
    testq   %rax, %rax
    jnz     .Lfound
.Lskip:
    incq    %rbx
    cmpb    $0, -1(%rbx)
    jne     .Lskip
    cmpb    $0, (%rbx)
    jne     .Ltry
.Lunavailable:
    movl    $1, %eax
    movl    $2, %edi
    leaq    .Lmissing(%rip), %rsi
    movl    $missing_len, %edx
    syscall
    movl    $60, %eax
    movl    $1, %edi
    syscall
.Lfound:
    movq    %rax, .Lclient(%rip)
    popq    %rbx
    ret
    .size   open_client, .-open_client
    .endif

    .macro  initialize_client
    .ifndef direct
    call    open_client
    .endif
    .endm
    .macro  resolve symbol
    .ifndef direct
    .pushsection .rodata
    .set    .Lname_\symbol, .
    .asciz  "\symbol"
    .popsection
    .pushsection .bss
    .balign 8
    .set    .Lptr_\symbol, .
    .skip   8
    .popsection
    movq    .Lclient(%rip), %rdi
    leaq    .Lname_\symbol(%rip), %rsi
    call    dlsym@PLT
    testq   %rax, %rax
    jz      .Lunavailable
    movq    %rax, .Lptr_\symbol(%rip)
    .endif
    .endm
    .macro  client_call symbol
    .ifdef  direct
    call    \symbol@PLT
    .else
    call    *.Lptr_\symbol(%rip)
    .endif
    .endm
