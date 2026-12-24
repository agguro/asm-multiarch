# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Format timestamp-derived nibbles in five UUID-style groups.
# Memory Layout: Archive uses 32 bytes and ten 16-byte iovecs. Subtree uses
#                36 printable bytes followed by LF and a NUL terminator.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60
    .equ    SYS_writev, 20
    .equ    DIGITS, 32
    .equ    GROUPS, 5
    .equ    LINE_LEN, DIGITS + GROUPS

    .section .rodata
.Lsizes:
    .byte   8, 4, 4, 4, 12
.Ldash:
    .byte   45
.Llf:
    .byte   10

    .section .bss
    .if     ARCHIVE
    .balign 8
.Lvectors:
    .skip   GROUPS * 32
.Ldigits:
    .skip   DIGITS
    .else
    .section .data
.Ldigits:
    .skip   8
    .byte   45
    .skip   4
    .byte   45
    .skip   4
    .byte   45
    .skip   4
    .byte   45
    .skip   12
    .byte   10, 0
    .endif

    .section .text
# Function:     _start
# Input:        User-mode RDTSC enabled; no arguments.
# Output:       One UUID-shaped line on stdout; exit 1 on output error.
# Clobbers:     Process entry. Keep aligned rsp and loop state in r12-r15.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    leaq    .Ldigits(%rip), %r12
    leaq    .Lsizes(%rip), %r13
    movl    $GROUPS, %r14d
    .if     ARCHIVE
    movl    $DIGITS, %r15d
    .else
.Lgroup:
    movzbl  (%r13), %r15d
    .endif
.Lsample:
    rdtsc
    .if     ARCHIVE
    # The archive combines the first low half and the second high half.
    movl    %eax, %edi
    rdtsc
    .else
    movl    %eax, %edi
    .endif
    shlq    $32, %rdx
    orq     %rdx, %rdi
    call    xorshift_step
    andl    $15, %eax
    .if     ARCHIVE
    movb    %al, (%r12)
    incq    %r12
    decl    %r15d
    jnz     .Lsample

    # Convert the packed array of byte-sized nibbles in place.
    leaq    .Ldigits(%rip), %r12
    movl    $DIGITS, %r15d
.Lconvert:
    movb    (%r12), %al
    .endif
    addb    $48, %al
    cmpb    $57, %al
    jbe     .Lstore
    addb    $39, %al                     # Map 10..15 to lowercase a..f
.Lstore:
    movb    %al, (%r12)
    incq    %r12
    decl    %r15d
    .if     ARCHIVE
    jnz     .Lconvert

    # Construct absolute pointers only at runtime, never in the PIE image.
    leaq    .Ldigits(%rip), %r12
    leaq    .Lvectors(%rip), %rsi
    movq    %rsi, %rdi
.Lpair:
    movzbl  (%r13), %ecx
    movq    %r12, (%rdi)
    movq    %rcx, 8(%rdi)
    addq    %rcx, %r12
    leaq    .Ldash(%rip), %rax
    leaq    .Llf(%rip), %rdx
    cmpq    $1, %r14
    cmoveq  %rdx, %rax
    movq    %rax, 16(%rdi)
    movq    $1, 24(%rdi)
    addq    $32, %rdi
    incq    %r13
    decl    %r14d
    jnz     .Lpair
    movl    $SYS_writev, %eax
    movl    $1, %edi
    movl    $2*GROUPS, %edx
    syscall
    .else
    jnz     .Lsample
    incq    %r12                         # Skip the prefilled separator
    incq    %r13
    decl    %r14d
    jnz     .Lgroup
    movl    $1, %edi
    leaq    .Ldigits(%rip), %rsi
    call    print_stringz
    .endif
    xorl    %edi, %edi
    cmpq    $LINE_LEN, %rax
    setne   %dil
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, . - _start

    .section .note.GNU-stack,"",@progbits
