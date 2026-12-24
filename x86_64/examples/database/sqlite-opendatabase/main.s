# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Open or create a SQLite database and report extended errors.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .bss
    .balign 8
handle:
    .skip   8

    .section .rodata
filename:
    .asciz  "test.sqlite"
opened:
    .asciz  "The database 'test.sqlite' is successfully opened"
failed:
    .asciz  "The database 'test.sqlite' could not be created"
diagnostic:
    .asciz  "The error returned is: %d - %s.\n"
references:
    .ascii  "More info can be found at: http://www.sqlite.org/c3ref/open.html and "
    .asciz  "http://www.sqlite.org/c3ref/close.html"

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    filename(%rip), %rdi
    leaq    handle(%rip), %rsi
    call    sqlite3_open@PLT
    movl    %eax, %ebx
    movq    handle(%rip), %r12
    testl   %ebx, %ebx
    jnz     .Lopen_error
    leaq    opened(%rip), %rdi
    call    puts@PLT
    testl   %eax, %eax
    sets    %bl
    movq    %r12, %rdi
    call    sqlite3_close@PLT
    testl   %eax, %eax
    jz      .Lfinish
    movl    %eax, %ebx                  # A failed close leaves the handle valid
    jmp     .Ldiagnose
.Lopen_error:
    leaq    failed(%rip), %rdi
    call    puts@PLT
.Ldiagnose:
    testq   %r12, %r12
    jz      .Lno_handle
    movq    %r12, %rdi
    call    sqlite3_extended_errcode@PLT
    movl    %eax, %ebx
    movq    %r12, %rdi
    call    sqlite3_errmsg@PLT
    jmp     .Lprint
.Lno_handle:
    movl    %ebx, %edi
    call    sqlite3_errstr@PLT
.Lprint:
    leaq    diagnostic(%rip), %rdi
    movl    %ebx, %esi
    movq    %rax, %rdx
    xorl    %eax, %eax
    call    printf@PLT                  # Consume the message before closing
    movq    %r12, %rdi
    call    sqlite3_close_v2@PLT
    movl    $1, %ebx
.Lfinish:
    leaq    references(%rip), %rdi
    call    puts@PLT
    testl   %eax, %eax
    js      .Lbad
    xorl    %edi, %edi
    call    fflush@PLT
    testl   %eax, %eax
    jz      .Lexit
.Lbad:
    movl    $1, %ebx
.Lexit:
    movl    %ebx, %edi
    call    exit@PLT
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
