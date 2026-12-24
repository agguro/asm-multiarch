# =============================================================================
# Project:      asm-linux-maintenance
# File:         array.inc
# Description:  Array initialization and 1000 outputs in five-column rows.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       Takuji Nishimura and Makoto Matsumoto, C version 2004/9/29.
# =============================================================================

    .equ    SYS_exit, 60

    .section .bss
    .balign 8
state:
    .skip   8*state_size
output:
    .skip   106*200+1

    .section .data
    .balign 8
index:
    .quad   state_size+1

    .section .rodata
    .balign 8
keys:
    .quad   0x12345, 0x23456, 0x34567, 0x45678
title:
    .ascii  "1000 outputs of genrand64_int64()\n"
    .equ    title_len, .-title

    .section .text
    .global _start
    .type   _start, @function
_start:
    .ifndef fallback
    leaq    keys(%rip), %rdi
    movl    $4, %esi
    call    init_by_array64
    .endif
    movl    $1, %edi
    leaq    title(%rip), %rsi
    movl    $title_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    leaq    output(%rip), %r12
    movl    $200, %ebx
.Lrow:
    movl    $5, %r13d
.Lfield:
    call    genrand64_int64
    movq    %r12, %rdi
    call    print_uint64
    movb    $' ', 20(%r12)
    addq    $21, %r12
    decl    %r13d
    jnz     .Lfield
    movb    $10, (%r12)
    incq    %r12
    decl    %ebx
    jnz     .Lrow
    movb    $10, (%r12)
    leaq    output(%rip), %rsi
    movl    $106*200+1, %edx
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
    .size   _start, .-_start

# Function:     init_by_array64
# Input:        rdi = key array, rsi = positive number of quadwords.
# Output:       Initialize state with two nonlinear mixing passes.
# Clobbers:     SysV caller-saved registers and flags.
    .type   init_by_array64, @function
init_by_array64:
    pushq   %rbx
    movq    %rdi, %r9
    movq    %rsi, %r10
    movl    $19650218, %edi
    call    init_genrand64              # Leaves state base in rsi
    movl    $1, %ebx
    xorl    %r8d, %r8d
    movl    $state_size, %ecx
    cmpq    %r10, %rcx
    cmovbq  %r10, %rcx
    .macro  pass factor, keyed
    movabsq $\factor, %r11
1:
    movq    -8(%rsi,%rbx,8), %rax
    movq    %rax, %rdx
    shrq    $62, %rdx
    xorq    %rdx, %rax
    imulq   %r11, %rax
    xorq    (%rsi,%rbx,8), %rax
    .if     \keyed
    addq    (%r9,%r8,8), %rax
    addq    %r8, %rax
    incq    %r8
    cmpq    %r10, %r8
    jb      2f
    xorl    %r8d, %r8d
2:
    .else
    subq    %rbx, %rax
    .endif
    movq    %rax, (%rsi,%rbx,8)
    incl    %ebx
    cmpl    $state_size, %ebx
    jb      3f
    movq    %rax, (%rsi)                # Last word precedes slot one on wrap
    movl    $1, %ebx
3:
    decq    %rcx
    jnz     1b
    .endm
    pass    3935559000370003845, 1
    movl    $state_size-1, %ecx
    pass    2862933555777941757, 0
    movabsq $0x8000000000000000, %rax
    movq    %rax, (%rsi)
    popq    %rbx
    ret
    .size   init_by_array64, .-init_by_array64

# Function:     print_uint64
# Input:        rax = unsigned integer, rdi = 20 writable bytes.
# Output:       Space-padded decimal field.
# Clobbers:     rax, rcx, rdx, r8, flags.
    .type   print_uint64, @function
print_uint64:
    movl    $20, %r8d
    movl    $10, %ecx
.Ldigit:
    xorl    %edx, %edx
    divq    %rcx
    addb    $'0', %dl
    decl    %r8d
    movb    %dl, (%rdi,%r8)
    testq   %rax, %rax
    jnz     .Ldigit
    testl   %r8d, %r8d
    jz      .Ldone
.Lpad:
    decl    %r8d
    movb    $' ', (%rdi,%r8)
    jnz     .Lpad
.Ldone:
    ret
    .size   print_uint64, .-print_uint64

    .section .note.GNU-stack,"",@progbits
