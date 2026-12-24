# =============================================================================
# Project:      asm-linux-maintenance
# File:         timed.inc
# Description:  Output and elapsed wall time for Agguro's math examples.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/time.inc"
    .equ    SYS_clock_gettime, 228
    .equ    CLOCK_REALTIME, 0
    .equ    SYS_exit, 60

    .section .bss
    .balign 8
begin_time:
    .skip   TS_bytes
end_time:
    .skip   TS_bytes
digits:
    .skip   39
digits_end:

    .section .rodata
point:
    .ascii  "."
    .equ    point_len, .-point

    .macro  output
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    .endm

    .macro  literal name
    leaq    \name(%rip), %rsi
    movl    $\name\()_len, %edx
    output
    .endm

    .macro  number reg
    movq    \reg, %rax
    xorl    %edx, %edx
    leaq    digits_end(%rip), %rdi
    call    Bits128ToDecimal
    output
    .endm

    .macro  timestamp dest
    movl    $SYS_clock_gettime, %eax
    movl    $CLOCK_REALTIME, %edi
    leaq    \dest(%rip), %rsi
    syscall
    testq   %rax, %rax
    js      .Lerror
    .endm

    .macro  duration
    movq    end_time+TS_seconds(%rip), %r14
    subq    begin_time+TS_seconds(%rip), %r14
    movq    end_time+TS_nanoseconds(%rip), %r15
    subq    begin_time+TS_nanoseconds(%rip), %r15
    jns     .Lseconds
    decq    %r14                        # Borrow across a second boundary
    addq    $1000000000, %r15
.Lseconds:
    testq   %r14, %r14
    js      .Lerror                     # Wall clock moved backwards
    number  %r14
    literal point
    movq    %r15, %rax
    xorl    %edx, %edx
    leaq    digits_end(%rip), %rdi
    call    Bits128ToDecimal
.Lpad:
    cmpq    $9, %rdx
    jae     .Lfraction
    decq    %rsi
    movb    $'0', (%rsi)
    incq    %rdx
    jmp     .Lpad
.Lfraction:
    output
    .endm
