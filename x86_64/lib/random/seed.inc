# =============================================================================
# Project:      asm-linux-maintenance
# File:         seed.inc
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Select a supplied seed or combine clock fields.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/time.inc"
    .equ    SYS_clock_gettime, 228
    .equ    CLOCK_REALTIME, 0

    .section .bss
    .balign 8
seed:
    .skip   8

    .section .text

# Function:     init_entropy
# Input:        rdi = seed. Zero selects seconds XOR nanoseconds.
# Output:       rax = installed seed. Clock failure uses zero.
# Clobbers:     rcx, rdi, rsi, r11, flags.
    .global init_entropy
    .type   init_entropy, @function
init_entropy:
    movq    %rdi, %rax
    testq   %rax, %rax
    jnz     .Lsave
    subq    $TS_bytes, %rsp
    movq    %rsp, %rsi
    movl    $CLOCK_REALTIME, %edi
    movl    $SYS_clock_gettime, %eax
    syscall
    testq   %rax, %rax
    js      .Lfallback
    movq    TS_seconds(%rsp), %rax
    xorq    TS_nanoseconds(%rsp), %rax
    jmp     .Lrelease
.Lfallback:
    xorl    %eax, %eax
.Lrelease:
    addq    $TS_bytes, %rsp
.Lsave:
    movq    %rax, seed(%rip)
    ret
    .size   init_entropy, .-init_entropy
