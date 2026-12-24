# =============================================================================
# Project:      asm-linux-maintenance
# File:         write_span.s
# Description:  Drain a byte span to a Linux descriptor without a runtime.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_write, 1
    .equ    EINTR, 4
    .equ    EIO, 5

    .section .text

# Function:     write_span
# Input:        edi = descriptor, rsi = readable bytes, rdx = count <= SSIZE_MAX.
# Output:       rax = full count or negative Linux errno. On failure a prefix
#               may have been written. Zero length succeeds without a syscall.
# Clobbers:     rcx, rsi, rdx, r8, r11, flags. Leaf; SIGPIPE policy unchanged.
    .global write_span
    .type   write_span, @function
write_span:
    .cfi_startproc
    movq    %rdx, %r8                   # Preserve full count across SYS_write
    testq   %rdx, %rdx
    jz      .Ldone
.Lwrite:
    movl    $SYS_write, %eax
    syscall                             # Linux destroys rcx and r11
    cmpq    $-EINTR, %rax
    je      .Lwrite
    testq   %rax, %rax
    js      .Lreturn                    # Includes nonblocking EAGAIN
    jz      .Lstalled
    addq    %rax, %rsi
    subq    %rax, %rdx
    jnz     .Lwrite                     # Resume exactly at the unwritten suffix
.Ldone:
    movq    %r8, %rax
.Lreturn:
    ret
.Lstalled:
    movq    $-EIO, %rax                 # Never spin on zero progress
    ret
    .cfi_endproc
    .size   write_span, .-write_span

    .section .note.GNU-stack,"",@progbits
