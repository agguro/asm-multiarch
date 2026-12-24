# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcd_big.s
# Description:  Convert a little-endian byte string by multiword double dabble.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bin2bcdP_big
# Input:        rdi = byte count n (1..2^32-1), rsi = n readable bytes,
#               rdx = disjoint writable span of 8 * ceil(155*n/1024) bytes.
# Output:       rax = low BCD word, rdx unchanged; units at low nibble.
#               Invalid count returns zero without accessing either span.
# Clobbers:     rcx, rdi, r8-r11, rflags. Saves rbx and r12. No calls.
    .global bin2bcdP_big
    .type   bin2bcdP_big, @function
bin2bcdP_big:
    .cfi_startproc
    xorl    %eax, %eax
    testq   %rdi, %rdi
    jz      .Lempty
    movl    %edi, %ecx
    cmpq    %rcx, %rdi
    jne     .Lempty

    pushq   %rbx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    pushq   %r12
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r12, -24
    # A word holds 16 digits. 155/1024 exceeds log10(256)/16.
    imulq   $155, %rdi, %r8
    addq    $1023, %r8
    shrq    $10, %r8
    leaq    (%rdx,%r8,8), %r8
    movq    %rdx, %rcx
.Lclear:
    movq    %rax, (%rcx)
    addq    $8, %rcx
    cmpq    %r8, %rcx
    jne     .Lclear

    movabsq $0x3333333333333333, %rbx
    movabsq $0x8888888888888888, %r12
.Lbyte:
    decq    %rdi
    movzbl  (%rsi,%rdi), %r9d           # Never read beyond the final byte
    movl    $8, %r10d
.Lbit:
    shlb    $1, %r9b
    setc    %r11b
    movq    %rdx, %rcx
.Lword:
    # Each valid nibble plus three fits four bits. Its high bit marks
    # digits 5..9; expand each mark to three before the carry shift.
    movq    (%rcx), %rax
    addq    %rbx, %rax
    andq    %r12, %rax
    shrq    $3, %rax
    leaq    (%rax,%rax,2), %rax
    addq    (%rcx), %rax
    btl     $0, %r11d
    rclq    $1, %rax
    setc    %r11b                       # Carry into the next BCD word
    movq    %rax, (%rcx)
    addq    $8, %rcx
    cmpq    %r8, %rcx
    jne     .Lword
    decl    %r10d
    jnz     .Lbit
    testq   %rdi, %rdi
    jnz     .Lbyte

    movq    (%rdx), %rax
    popq    %r12
    .cfi_restore %r12
    .cfi_adjust_cfa_offset -8
    popq    %rbx
    .cfi_restore %rbx
    .cfi_adjust_cfa_offset -8
.Lempty:
    ret
    .cfi_endproc
    .size   bin2bcdP_big, .-bin2bcdP_big

    .section .note.GNU-stack,"",@progbits
