# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate blocking FIFO peers and decimal byte counts.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/fifos.html

    .equ    SYS_read, 0
    .equ    SYS_open, 2
    .equ    SYS_close, 3
    .equ    SYS_lstat, 6
    .equ    SYS_exit, 60
    .equ    SYS_unlink, 87
    .equ    SYS_mknod, 133
    .equ    EINTR, 4
    .equ    EEXIST, 17
    .equ    fifo_mode, 010600
    .equ    nofollow, 0x20000
    .equ    capacity, 300

    .section .rodata
filename:
    .asciz  "fifo-buffer"
waiting:
    .ifdef  speaker
    .ascii  "waiting for readers...\n"
    .else
    .ascii  "waiting for writers...\n"
    .endif
    .equ    waiting_len, .-waiting
connected:
    .ifdef  speaker
    .ascii  "got a reader--type some stuff\n"
    .else
    .ascii  "got a writer\n"
    .endif
    .equ    connected_len, .-connected
prefix:
    .ifdef  speaker
    .ascii  "speak: wrote "
    .else
    .ascii  "tick: read "
    .endif
    .equ    prefix_len, .-prefix
suffix:
    .ifdef  speaker
    .ascii  " bytes\n"
    .else
    .ascii  " bytes: \""
    .endif
    .equ    suffix_len, .-suffix
ending:
    .ascii  "\"\n"
    .equ    ending_len, .-ending

    .section .bss
metadata:
    .skip   144
buffer:
    .skip   capacity
digits:
    .skip   3

    .macro  output label, length
    leaq    \label(%rip), %rsi
    movq    \length, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    xorl    %r14d, %r14d                # Only the creator removes the FIFO
    leaq    filename(%rip), %rdi
    movl    $fifo_mode, %esi
    xorl    %edx, %edx
    movl    $SYS_mknod, %eax
    syscall
    testq   %rax, %rax
    jz      .Lcreated
    cmpq    $-EEXIST, %rax
    jne     .Lbad
    leaq    metadata(%rip), %rsi
    movl    $SYS_lstat, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    movl    metadata+24(%rip), %eax     # Linux AMD64 stat.st_mode
    andl    $0170000, %eax
    cmpl    $010000, %eax
    jne     .Lbad
    jmp     .Lopen
.Lcreated:
    incl    %r14d
.Lopen:
    output  waiting, $waiting_len
    leaq    filename(%rip), %rdi
    .ifdef  speaker
    movl    $nofollow+1, %esi
    .else
    movl    $nofollow, %esi
    .endif
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    movl    %eax, %r12d
    output  connected, $connected_len
    xorl    %r15d, %r15d
.Lnext:
    .ifdef  speaker
    xorl    %ebx, %ebx
.Linput:
    leaq    buffer(%rip), %rsi
    addq    %rbx, %rsi
    movl    $1, %edx
    xorl    %edi, %edi
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Linput
    testq   %rax, %rax
    js      .Lbad
    jz      .Lsend
    cmpb    $10, (%rsi)
    jne     .Ltake
    testl   %r15d, %r15d                # LF after a full chunk ends that line
    jz      .Lsend
    xorl    %r15d, %r15d
    jmp     .Linput
.Ltake:
    xorl    %r15d, %r15d
    incl    %ebx
    cmpl    $capacity, %ebx
    jb      .Linput
    incl    %r15d
.Lsend:
    testl   %ebx, %ebx
    jz      .Ldone
    movl    %r12d, %edi
    leaq    buffer(%rip), %rsi
    movq    %rbx, %rdx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .else
    movl    %r12d, %edi
    leaq    buffer(%rip), %rsi
    movl    $capacity, %edx
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lnext
    testq   %rax, %rax
    js      .Lbad
    movq    %rax, %rbx
    .endif

    output  prefix, $prefix_len
    # Divide three times and suppress leading zeros except the units digit.
    movl    %ebx, %eax
    leaq    digits+3(%rip), %rsi
    movl    $3, %ecx
    movl    $10, %edi
.Ldivide:
    xorl    %edx, %edx
    divl    %edi
    addb    $'0', %dl
    decq    %rsi
    movb    %dl, (%rsi)
    decl    %ecx
    jnz     .Ldivide
    movl    $3, %edx
.Lskip:
    cmpb    $'0', (%rsi)
    jne     .Lprint
    incq    %rsi
    decl    %edx
    cmpl    $1, %edx
    ja      .Lskip
.Lprint:
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    output  suffix, $suffix_len
    .ifndef speaker
    output  buffer, %rbx
    output  ending, $ending_len
    testq   %rbx, %rbx
    jz      .Ldone
    .endif
    jmp     .Lnext
.Ldone:
    movl    %r12d, %edi
    movl    $SYS_close, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    xorl    %ebx, %ebx
    jmp     .Lcleanup
.Lbad:
    movl    $1, %ebx
.Lcleanup:
    testl   %r14d, %r14d
    jz      .Lexit
    leaq    filename(%rip), %rdi
    movl    $SYS_unlink, %eax
    syscall
    testq   %rax, %rax
    jns     .Lexit
    movl    $1, %ebx
.Lexit:
    movl    %ebx, %edi
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
