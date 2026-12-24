# =============================================================================
# Project:      asm-linux-maintenance
# File:         histogram.inc
# Description:  Draw 255 values from 1 through 9 and print the frequency table.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    samples, 255                # A single byte counter must hold all
    .equ    SYS_exit, 60

    .section .bss
table:
    .skip   9
report:
    .skip   1024                        # 510 bytes of draws and <=270 of counts

    .section .rodata
heading:
    .ascii  "number of generated "
    .equ    heading_len, .-heading
separator:
    .ascii  "'s : "
    .equ    separator_len, .-separator

    .section .text
    .global _start
    .type   _start, @function
_start:
    call    initialize
    leaq    table(%rip), %r12
    leaq    report(%rip), %rdi
    movl    $samples, %ebx
.Ldraw:
    movl    $1, %eax
    movl    $9, %edx
    call    generate_random
    incb    -1(%r12,%rax)
    andb    $15, %al                    # Original nibble-to-hex conversion
    orb     $'0', %al
    cmpb    $'9', %al
    jbe     .Ldigit
    addb    $7, %al
.Ldigit:
    stosb
    decl    %ebx
    jz      .Lcounts
    movb    $',', %al
    stosb
    jmp     .Ldraw
.Lcounts:
    movb    $10, %al
    stosb
    movl    $1, %ebx
.Lline:
    leaq    heading(%rip), %rsi
    movl    $heading_len, %ecx
    rep movsb
    movl    %ebx, %eax
    call    byte_decimal
    leaq    separator(%rip), %rsi
    movl    $separator_len, %ecx
    rep movsb
    movb    -1(%r12,%rbx), %al
    call    byte_decimal
    movb    $10, %al
    stosb
    incl    %ebx
    cmpl    $10, %ebx
    jb      .Lline
    leaq    report(%rip), %rsi
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     generate_random
# Input:        rax = lower, rdx = upper, 1 <= lower <= upper <= 9.
# Output:       rax = sample in the inclusive interval.
# Clobbers:     rdx, flags. next_word preserves rdi and callee-saved registers.
    .type   generate_random, @function
generate_random:
    pushq   %rbx
    pushq   %r12
    subq    $8, %rsp
    leaq    -1(%rax), %r12
    movq    %rdx, %rbx
    subq    %r12, %rbx
    call    next_word
    xorl    %edx, %edx
    divq    %rbx
    testq   %rdx, %rdx
    cmovzq  %rbx, %rdx                  # Exact multiples map to the upper bound
    leaq    (%rdx,%r12), %rax
    addq    $8, %rsp
    popq    %r12
    popq    %rbx
    ret
    .size   generate_random, .-generate_random

# Function:     byte_decimal
# Input:        al = unsigned byte, rdi = space for three digits.
# Output:       Advance rdi by one to three decimal characters.
# Clobbers:     rax, rcx, rdx, r8, r9, flags.
    .type   byte_decimal, @function
byte_decimal:
    movzbl  %al, %eax
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    movl    $10, %r9d
.Lpack:
    xorl    %edx, %edx
    idivq   %r9
    orb     $'0', %dl
    shrdq   $8, %rdx, %r8
    addl    $8, %ecx
    testb   %al, %al
    jnz     .Lpack
    shldq   %cl, %r8, %rax              # Right-align packed ASCII in eax
    rorl    $16, %eax
    testb   %al, %al
    jz      .Ltens
    stosb
.Ltens:
    roll    $8, %eax
    testb   %al, %al
    jz      .Lunits
    stosb
.Lunits:
    roll    $8, %eax
    stosb
    ret
    .size   byte_decimal, .-byte_decimal

    .section .note.GNU-stack,"",@progbits
