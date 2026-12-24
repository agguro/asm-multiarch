# =============================================================================
# Project:      asm-linux-maintenance
# File:         format_probe.s
# Description:  Capture register results for the independent formatting oracle.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     format_probe
# Input:        rdi, rsi, rdx = formatter arguments; rcx = target function;
#               r8 = writable array of four quadwords.
# Output:       Store rax, rsi, rdx and rdi in that order. Return DF in eax.
# Clobbers:     SysV volatile registers and flags; stack aligned at call.
    .global format_probe
    .type   format_probe, @function
format_probe:
    .cfi_startproc
    pushq   %r8                         # Retain destination and align stack
    .cfi_adjust_cfa_offset 8
    call    *%rcx
    popq    %r8
    .cfi_adjust_cfa_offset -8
    movq    %rax, (%r8)
    movq    %rsi, 8(%r8)
    movq    %rdx, 16(%r8)
    movq    %rdi, 24(%r8)
    pushfq
    .cfi_adjust_cfa_offset 8
    popq    %rax
    .cfi_adjust_cfa_offset -8
    cld                                 # Protect the harness even on failure
    andl    $1024, %eax
    ret
    .cfi_endproc
    .size   format_probe, .-format_probe


    .section .text

# Function:     vector_probe
# Input:        rdi = destination, rsi = source, rdx = byte width 16 or 32,
#               rcx = matching vector routine; AVX or AVX2 respectively.
# Output:       Tail call with xmm0 or ymm0 loaded, destination unchanged.
# Clobbers:     vector register 0, flags and callee scratch. No stack frame.
    .global vector_probe
    .type   vector_probe, @function
vector_probe:
    .cfi_startproc
    cmpq    $16, %rdx
    je      .Lshort
    vmovdqu (%rsi), %ymm0
    jmp     *%rcx
.Lshort:
    vmovdqu (%rsi), %xmm0
    jmp     *%rcx
    .cfi_endproc
    .size   vector_probe, .-vector_probe

# Function:     hex_pair_probe
# Input:        rdi = output, rsi = low half, rdx = high half, rcx = target.
# Output:       Tail call the custom rdx:rax interleaved hex routine.
# Clobbers:     rax and target scratch. No stack frame.
    .global hex_pair_probe
    .type   hex_pair_probe, @function
hex_pair_probe:
    .cfi_startproc
    movq    %rsi, %rax
    jmp     *%rcx
    .cfi_endproc
    .size   hex_pair_probe, .-hex_pair_probe

# Function:     digits_probe
# Input:        rdi = integer, rsi = target, rdx = three writable quadwords.
# Output:       Capture rax, rdx and r8; eax = DF mask.
# Clobbers:     SysV scratch and flags. Poison incoming count and high digits.
    .global digits_probe
    .type   digits_probe, @function
digits_probe:
    .cfi_startproc
    pushq   %rdx
    .cfi_adjust_cfa_offset 8
    movq    $-1, %rcx
    movq    $-1, %rdx
    call    *%rsi
    popq    %rcx
    .cfi_adjust_cfa_offset -8
    movq    %rax, (%rcx)
    movq    %rdx, 8(%rcx)
    movq    %r8, 16(%rcx)
    pushfq
    .cfi_adjust_cfa_offset 8
    popq    %rax
    .cfi_adjust_cfa_offset -8
    cld
    andl    $1024, %eax
    ret
    .cfi_endproc
    .size   digits_probe, .-digits_probe

    .section .note.GNU-stack,"",@progbits
