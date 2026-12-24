# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Credits:      Buffer clearing adapted from GunnerInc (DreamInCode).
# Description:  Echo a bounded line and drain excess input through LF or EOF.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    LIMIT, 15
    .equ    LF, 10
    .equ    EINTR, 4
    .equ    SYS_read, 0
    .equ    SYS_exit, 60

    .section .rodata
.Lprompt:
    .if     ARCHIVE
    .ascii  "Enter some text, only first 15 characters will be replied: "
    .else
    .ascii  "Enter text (max 15 chars): "
    .endif
    .equ    PROMPT_SIZE, . - .Lprompt

    .section .bss
.Lline:
    .skip   LIMIT + 1
.Lscratch:
    .skip   1

    .section .text
# Function:     _start
# Input:        One byte stream on stdin.
# Output:       Prompt and truncated line on stdout; exit 1 on I/O error.
# Clobbers:     Process entry, no caller. Initial stack stays aligned.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    movl    $1, %edi
    leaq    .Lprompt(%rip), %rsi
    movl    $PROMPT_SIZE, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror

    # Read exactly one line even when several arrive in one pipe write.
    leaq    .Lline(%rip), %r12
    xorl    %r13d, %r13d
.Lnext:
    leaq    (%r12,%r13), %rsi
    .if     !ARCHIVE
    # Subtree uses a separate discard byte; archive reuses slot sixteen.
    cmpq    $LIMIT, %r13
    jne     .Lread
    leaq    .Lscratch(%rip), %rsi
    .endif
.Lread:
    movl    $SYS_read, %eax
    xorl    %edi, %edi
    movl    $1, %edx
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lerror
    jz      .Lecho
    cmpb    $LF, (%rsi)
    je      .Lecho
    cmpq    $LIMIT, %r13
    je      .Lnext
    incq    %r13
    jmp     .Lnext

.Lecho:
    movb    $LF, (%r12,%r13)
    leaq    1(%r13), %rdx
    movq    %r12, %rsi
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, . - _start

    .section .note.GNU-stack,"",@progbits
