# =============================================================================
# Project:      asm-linux-maintenance
# File:         ipc_key.s
# Description:  Compute a System V IPC key from file metadata and a project byte.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/mq.html

    .equ    SYS_open, 2
    .equ    SYS_close, 3
    .equ    SYS_fstat, 5
    .equ    stat_size, 144

    .section .text

# Function:     ipc_key
# Input:        rdi = terminated path, sil = project ID (nonzero).
# Output:       rax = zero-extended 32-bit ftok key or negative Linux errno.
# Clobbers:     SysV caller-saved registers and flags.
    .global ipc_key
    .type   ipc_key, @function
ipc_key:
    movzbl  %sil, %r8d
    shll    $24, %r8d
    movl    $0x200000, %esi             # O_PATH, only need fstat metadata
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lreturn
    movl    %eax, %edi
    subq    $stat_size, %rsp
    movq    %rsp, %rsi
    movl    $SYS_fstat, %eax
    syscall
    movq    %rax, %r9
    movl    $SYS_close, %eax
    syscall
    movq    %r9, %rax
    testq   %rax, %rax
    js      .Ldone
    movzbl  (%rsp), %eax                # Low eight bits of st_dev
    shll    $16, %eax
    movw    8(%rsp), %ax                # Low sixteen bits of st_ino
    orl     %r8d, %eax                   # Keys can collide, require exclusive creation
.Ldone:
    addq    $stat_size, %rsp
.Lreturn:
    ret
    .size   ipc_key, .-ipc_key

    .section .note.GNU-stack,"",@progbits
