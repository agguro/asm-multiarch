# =============================================================================
# Project:      asm-linux-maintenance
# File:         sleep.s
# Description:  Issue a Linux nanosleep request for whole seconds.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/time.inc"
    .section .text

# Function:     sleep
# Input:        rdi = signed seconds, nonnegative for a valid request.
# Output:       rax = zero or negative Linux errno, including -EINTR.
# Clobbers:     rdi, rsi, rcx, r11, flags. Leaf; 16 bytes of stack storage.
    .global sleep
    .type   sleep, @function
sleep:
    .cfi_startproc
    subq    $TS_bytes, %rsp
    .cfi_adjust_cfa_offset TS_bytes
    movq    %rdi, TS_seconds(%rsp)
    movq    $0, TS_nanoseconds(%rsp)
    movq    %rsp, %rdi
    xorl    %esi, %esi                  # No remaining-time output or retry
    movl    $SYS_nanosleep, %eax
    syscall
    addq    $TS_bytes, %rsp
    .cfi_adjust_cfa_offset -TS_bytes
    ret
    .cfi_endproc
    .size   sleep, .-sleep

    .section .note.GNU-stack,"",@progbits
