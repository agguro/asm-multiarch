# =============================================================================
# Project:      asm-linux-maintenance
# File:         exec.inc
# Description:  Execute a sibling with explicit argv and envp after fork.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_fork, 57
    .equ    SYS_execve, 59
    .equ    SYS_exit, 60
    .equ    SYS_readlink, 89
    .equ    path_limit, 4096

    .section .rodata
self:
    .asciz  "/proc/self/exe"
fork_error:
    .ascii  "fork error\n"
    .equ    fork_len, .-fork_error
wait_error:
    .ascii  "wait4 error\n"
    .equ    wait_len, .-wait_error
exec_error:
    .ascii  "execve error\n"
    .equ    exec_len, .-exec_error

    .section .bss
path:
    .skip   path_limit+filename_len

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfork_error
    jz      .Lchild
    movq    %rax, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lwait_error
    testb   $127, %dl
    jnz     .Lwait_error
    movzbl  %dh, %edi                   # Propagate the helper's exit status
    jmp     .Lexit
.Lchild:
    # Resolve relative to the installed pair, independent of the caller's cwd.
    leaq    self(%rip), %rdi
    leaq    path(%rip), %rsi
    movl    $path_limit, %edx
    movl    $SYS_readlink, %eax
    syscall
    cmpq    $path_limit, %rax
    jae     .Lexec_error                # Also rejects negative syscall errors
    leaq    (%rsi,%rax), %rdi
.Lslash:
    cmpq    %rsi, %rdi
    je      .Lexec_error
    decq    %rdi
    cmpb    $'/', (%rdi)
    jne     .Lslash
    incq    %rdi
    leaq    filename(%rip), %rsi
    movl    $filename_len, %ecx
    rep movsb
    vectors                             # Build both terminated lists on stack
    leaq    path(%rip), %rdi
    movl    $SYS_execve, %eax
    syscall
.Lexec_error:
    andq    $-16, %rsp
    leaq    exec_error(%rip), %rsi
    movl    $exec_len, %edx
    movl    $127, %ebx
    jmp     .Lreport
.Lfork_error:
    leaq    fork_error(%rip), %rsi
    movl    $fork_len, %edx
    jmp     .Lbad
.Lwait_error:
    leaq    wait_error(%rip), %rsi
    movl    $wait_len, %edx
.Lbad:
    movl    $1, %ebx
.Lreport:
    movl    $2, %edi
    call    write_span
    movl    %ebx, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
