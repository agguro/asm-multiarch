# =============================================================================
# Project:      asm-linux-maintenance
# File:         cwd.inc
# Description:  Grow a private program-break buffer until getcwd succeeds.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_brk, 12
    .equ    SYS_getcwd, 79
    .equ    ERANGE, 34

# Macro:        cwd_acquire
# Input:        Positive constant step, memory and path failure labels.
# Output:       r12 = original break, rax = path length including the NUL.
#               Release via cwd_release on both success and failure.
# Clobbers:     rax, rcx, rdi, rsi, r11-r13, flags. Sole brk owner only.
    .macro  cwd_acquire step, memory_error, path_error
    xorl    %edi, %edi
    movl    $SYS_brk, %eax
    syscall
    movq    %rax, %r12
    movq    %rax, %r13
1:
    addq    $\step, %r13
    jc      \memory_error
    movq    %r13, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %r13, %rax                   # Linux returns the actual new break
    jne     \memory_error
    movq    %r12, %rdi
    movq    %r13, %rsi
    subq    %r12, %rsi
    movl    $SYS_getcwd, %eax
    syscall
    cmpq    $-ERANGE, %rax               # Never retry missing-directory errors
    je      1b
    testq   %rax, %rax
    js      \path_error

    .endm

# Macro:        cwd_release
# Input:        r12 = saved break, r14d = exit status.
# Output:       Force r14d to 1 if restoring the break fails.
# Clobbers:     rax, rcx, rdi, r11, flags.
    .macro  cwd_release
    movq    %r12, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %r12, %rax
    je      1f
    movl    $1, %r14d
1:
    .endm
