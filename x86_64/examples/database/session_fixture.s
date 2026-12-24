# =============================================================================
# Project:      asm-linux-maintenance
# File:         session_fixture.s
# Description:  Local client test double with deterministic faults and teardown.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
mode:
    .asciz  "FAULT"
version:
    .asciz  "fixture-9"
error:
    .asciz  "fixture error"
events:
    .ascii  "CEF"
    .section .bss
fault:
    .skip   1
connection:
    .skip   1

    .section .text
    .macro  entry name
    .global \name
    .type   \name, @function
    \name:
    .endm
    .macro  trace offset
    movl    $1, %eax
    movl    $2, %edi
    leaq    events+\offset(%rip), %rsi
    movl    $1, %edx
    syscall
    ret
    .endm

# Function:     mysql_server_init
# Input:        Zero argument count and null vectors.
# Output:       Record the test selector and return nonzero for library failure.
# Clobbers:     Volatile registers and flags.
    entry   mysql_server_init
    pushq   %rbp
    leaq    mode(%rip), %rdi
    call    getenv@PLT
    popq    %rbp
    testq   %rax, %rax
    jz      .Lnull
    movb    (%rax), %al
    movb    %al, fault(%rip)
    cmpb    $'L', %al
    sete    %al
    movzbl  %al, %eax
    ret
.Lnull:
    xorl    %eax, %eax
    ret
    .size   mysql_server_init, .-mysql_server_init

# The connection is opaque. Reject a missing socket or unexpected flags.
    entry   mysql_init
    cmpb    $'I', fault(%rip)
    je      .Lnull
    leaq    connection(%rip), %rax
    ret
    .size   mysql_init, .-mysql_init

    entry   mysql_real_connect
    cmpb    $'C', fault(%rip)
    je      .Lnull
    cmpl    $3306, %r9d
    jne     .Lnull
    cmpq    $0, 16(%rsp)
    jne     .Lnull
    movq    8(%rsp), %rax
    movabsq $0x2e6c7173796d2f2e, %r10     # "./mysql."
    cmpq    %r10, (%rax)
    jne     .Lnull
    cmpl    $0x6b636f73, 8(%rax)          # "sock"
    jne     .Lnull
    cmpb    $0, 12(%rax)
    jne     .Lnull
    cmpb    $0, (%rcx)
    jne     .Lnull
    movq    %rdi, %rax
    ret
    .size   mysql_real_connect, .-mysql_real_connect

    entry   mysql_get_server_info
    cmpb    $'V', fault(%rip)
    je      .Lnull
    leaq    version(%rip), %rax
    ret
    .size   mysql_get_server_info, .-mysql_get_server_info

    entry   mysql_error
    leaq    error(%rip), %rax
    ret
    .size   mysql_error, .-mysql_error

    entry   mysql_close
    trace   0
    .size   mysql_close, .-mysql_close

    entry   mysql_server_end
    trace   1
    .size   mysql_server_end, .-mysql_server_end

    .section .note.GNU-stack,"",@progbits

    .section .rodata
statement:
    .ifdef  uuid_fixture
    .asciz  "select uuid()"
first:
    .asciz  "01234567-89ab-1def-8123-456789abcdef"
    .else
    .asciz  "show databases"
first:
    .asciz  "alpha"
    .endif
second:
    .asciz  "test%db"
    .section .bss
    .balign 8
row:
    .skip   8
count:
    .skip   1

    .section .text
# Check the actual request. Inject independent return and errno failures.
    entry   mysql_query
    cmpb    $'Q', fault(%rip)
    je      .Lreject
    leaq    statement(%rip), %rdi
    jmp     strcmp@PLT
.Lreject:
    movl    $1, %eax
    ret
    .size   mysql_query, .-mysql_query

    entry   mysql_errno
    cmpb    $'E', fault(%rip)
    je      .Lreject
    cmpb    $'F', fault(%rip)
    jne     .Lnull
    cmpb    $0, count(%rip)
    je      .Lnull
    movl    $2013, %eax
    ret
    .size   mysql_errno, .-mysql_errno

    entry   mysql_use_result
    cmpb    $'R', fault(%rip)
    je      .Lnull
    leaq    row(%rip), %rax
    ret
    .size   mysql_use_result, .-mysql_use_result

# Rows point at read-only fields so an in-place newline would fault.
    entry   mysql_fetch_row
    cmpb    $'Z', fault(%rip)
    je      .Lnull
    leaq    first(%rip), %rdx
    cmpb    $0, count(%rip)
    je      .Lfield
    .ifdef  uuid_fixture
    jmp     .Lnull
    .endif
    cmpb    $'F', fault(%rip)
    je      .Lnull
    cmpb    $1, count(%rip)
    jne     .Lnull
    leaq    second(%rip), %rdx
    cmpb    $'N', fault(%rip)
    jne     .Lfield
    xorl    %edx, %edx
.Lfield:
    incb    count(%rip)
    leaq    row(%rip), %rax
    movq    %rdx, (%rax)
    ret
    .size   mysql_fetch_row, .-mysql_fetch_row

    entry   mysql_free_result
    trace   2
    .size   mysql_free_result, .-mysql_free_result
