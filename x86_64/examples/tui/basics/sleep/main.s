# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show a five-second Linux sleep between two terminal messages.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    STDOUT, 1
    .equ    SYS_exit, 60
    .equ    SECONDS, 5

    .section .rodata
.Lbefore:
    .ascii  "sleeping for 5 seconds...\n"
    .equ    BEFORE_BYTES, .-.Lbefore
.Lafter:
    .ascii  "back up and running.\n"
    .equ    AFTER_BYTES, .-.Lafter

    .section .text

# Function:     _start
# Input:        Linux process entry, stack aligned to sixteen. No arguments.
# Output:       Exit 0 after both messages; exit 1 on write or sleep error.
# Clobbers:     Volatile registers and flags. No return to a caller.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    movl    $STDOUT, %edi
    leaq    .Lbefore(%rip), %rsi
    movl    $BEFORE_BYTES, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror

    movl    $SECONDS, %edi
    call    sleep
    testq   %rax, %rax                  # Never report success after interruption
    js      .Lerror
    movl    $STDOUT, %edi
    leaq    .Lafter(%rip), %rsi
    movl    $AFTER_BYTES, %edx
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
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
