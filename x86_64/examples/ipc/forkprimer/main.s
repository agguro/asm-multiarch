# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report both process IDs and an interactive child exit status.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/fork.html

    .equ    SYS_fork, 57
    .equ    SYS_exit, 60
    .equ    SYS_getpid, 39
    .equ    SYS_getppid, 110
    .equ    SYS_read, 0
    .equ    EINTR, 4

    .section .data
parent:
    .ascii  "PARENT: This is the parent process!\nPARENT: My PID is "
    .equ    parent_len, .-parent
    .skip   21
offspring:
    .ascii  "PARENT: My child's PID is "
    .equ    offspring_len, .-offspring
    .skip   21
waiting:
    .ascii  "PARENT: I'm now waiting for my child to exit()...\n"
    .equ    waiting_len, .-waiting
status:
    .ascii  "PARENT: My child's exit status is: "
    .equ    status_len, .-status
    .skip   21
farewell:
    .ascii  "PARENT: I'm outta here!\n"
    .equ    farewell_len, .-farewell
child:
    .ascii  " CHILD: This is the child process!\n CHILD: My PID is "
    .equ    child_len, .-child
    .skip   21
ancestor:
    .ascii  " CHILD: My parent's PID is "
    .equ    ancestor_len, .-ancestor
    .skip   21
prompt:
    .ascii  " CHILD: Enter my exit status (make it small 0-255): "
    .equ    prompt_len, .-prompt
bye:
    .ascii  " CHILD: I'm outta here!\n"
    .equ    bye_len, .-bye
fork_error:
    .ascii  "Fork error\n"
    .equ    fork_error_len, .-fork_error
wait_error:
    .ascii  "Wait4 error\n"
    .equ    wait_error_len, .-wait_error
input:
    .byte   0

    .macro  show label, number=0
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %edx
    .if     \number
    call    decimal_line
    .endif
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    jns     1f
    movl    $1, %r13d
1:
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    xorl    %r13d, %r13d
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfork_error
    jz      .Lchild
    movq    %rax, %r12
    movl    $SYS_getpid, %eax
    syscall
    show    parent, 1
    movq    %r12, %rax
    show    offspring, 1
    show    waiting
    movq    %r12, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lwait_error
    testb   $127, %dl                   # Only normal exits carry a status byte
    jnz     .Lwait_error
    movzbl  %dh, %eax
    show    status, 1
    show    farewell
    movl    %r13d, %edi
    jmp     .Lexit
.Lchild:
    movl    $SYS_getpid, %eax
    syscall
    show    child, 1
    movl    $SYS_getppid, %eax
    syscall
    show    ancestor, 1
    show    prompt
    testl   %r13d, %r13d
    jnz     .Lbad
    xorl    %r12d, %r12d
    movl    $3, %ebx
    leaq    input(%rip), %rsi
.Lread:
    movl    $SYS_read, %eax
    xorl    %edi, %edi
    movl    $1, %edx
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lbad
    jz      .Ldone
    movzbl  (%rsi), %eax
    cmpb    $10, %al
    je      .Ldone
    testl   %ebx, %ebx
    jz      .Lread                      # Drain extra bytes until LF or EOF
    testb   %al, %al
    jz      .Ldrain
    movl    %r12d, %edx
    movb    %dl, %dh
    shlb    $3, %dh
    shlb    $1, %dl
    addb    %dh, %dl                    # Ten times the accumulator modulo 256
    andb    $15, %al                    # Historical low nibble, even for letters
    addb    %al, %dl
    movzbl  %dl, %r12d
    decl    %ebx
    jmp     .Lread
.Ldrain:
    xorl    %ebx, %ebx
    jmp     .Lread
.Ldone:
    show    bye
    movl    %r12d, %edi
    jmp     .Lexit
.Lfork_error:
    show    fork_error
    jmp     .Lbad
.Lwait_error:
    show    wait_error
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
