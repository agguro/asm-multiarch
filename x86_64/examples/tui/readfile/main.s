# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Copy a sized file bytewise; report Linux errno in hexadecimal.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/file.inc"
    .equ    SYS_read, 0
    .equ    SYS_exit, 60
    .equ    EINTR, 4
    .equ    NIBBLES, 16

    .section .rodata
.Lusage:
    .ascii  "usage: readfile filename\n"
    .equ    USAGE_LEN, . - .Lusage
.Lmessage:
    .ascii  "The program terminated with error: 0x"
    .equ    MESSAGE_LEN, . - .Lmessage
.Lnewline:
    .byte   10

    .section .bss
    .balign 8
.Lstat:
    .skip   STAT_bytes
.Lbyte:
    .skip   1
.Lhex:
    .skip   NIBBLES + 1

    .section .text
# Function:     _start
# Input:        Initial Linux stack with exactly one filename argument.
# Output:       stdout data, usage or error; status 0, 2 or 1 respectively.
# Clobbers:     Process entry. Aligned stack; r12 = fd, r13 = bytes left.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    cmpq    $2, (%rsp)
    jne     .Lusage_error
    movq    16(%rsp), %rdi
    movl    $O_CLOEXEC, %esi             # Read only; no creation mode
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lreport
    movq    %rax, %r12
    movq    %r12, %rdi
    leaq    .Lstat(%rip), %rsi
    movl    $SYS_fstat, %eax
    syscall
    testq   %rax, %rax
    js      .Lcleanup
    movq    .Lstat+STAT_size(%rip), %r13
    testq   %r13, %r13
    jle     .Lclose

    # A size snapshot bounds the loop; a shrinking file can reach EOF early.
.Lread:
    movq    %r12, %rdi
    leaq    .Lbyte(%rip), %rsi
    movl    $1, %edx
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lcleanup
    jz      .Lclose
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lcleanup
    decq    %r13
    jnz     .Lread
    movl    $1, %edi
    leaq    .Lnewline(%rip), %rsi
    movl    $1, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lcleanup
.Lclose:
    movq    %r12, %rdi
    movl    $SYS_close, %eax
    syscall
    testq   %rax, %rax
    js      .Lreport
    xorl    %edi, %edi
    jmp     .Lexit

.Lusage_error:
    movl    $1, %edi
    leaq    .Lusage(%rip), %rsi
    movl    $USAGE_LEN, %edx
    call    write_span
    movl    $2, %edi
    jmp     .Lexit

.Lcleanup:
    movq    %rax, %r14                   # Preserve first failure across close
    movq    %r12, %rdi
    movl    $SYS_close, %eax
    syscall
    movq    %r14, %rax
.Lreport:
    negq    %rax
    movq    %rax, %r14
    movl    $1, %edi
    leaq    .Lmessage(%rip), %rsi
    movl    $MESSAGE_LEN, %edx
    call    write_span
    movq    %r14, %rax
    leaq    .Lhex(%rip), %rsi
    xorl    %r8d, %r8d
    movl    $NIBBLES, %ecx
.Ldigit:
    .if     ARCHIVE
    # Carry moves one high bit at a time into the low nibble of DL.
    xorl    %edx, %edx
    .rept   4
    rclq    $1, %rax
    rclb    $1, %dl
    .endr
    .else
    rolq    $4, %rax
    movl    %eax, %edx
    andl    $15, %edx
    .endif
    testl   %r8d, %r8d
    jnz     .Lencode
    testb   %dl, %dl
    jz      .Lnext
.Lencode:
    cmpb    $9, %dl
    jbe     .Ldecimal
    addb    $7, %dl
.Ldecimal:
    addb    $48, %dl
    movb    %dl, (%rsi,%r8)
    incq    %r8
.Lnext:
    decl    %ecx
    jnz     .Ldigit
    movb    $10, (%rsi,%r8)
    leaq    1(%r8), %rdx
    movl    $1, %edi
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, . - _start

    .section .note.GNU-stack,"",@progbits
