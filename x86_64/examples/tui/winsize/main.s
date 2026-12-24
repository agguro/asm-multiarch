# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Display four unsigned terminal dimensions from stdout.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_ioctl, 16
    .equ    SYS_exit, 60
    .equ    TIOCGWINSZ, 0x5413
    .equ    FIELDS, 4
    .equ    CAPACITY, 5

    .section .rodata
.Llabels:
    .asciz  "rows    : "
    .equ    STRIDE, . - .Llabels
    .asciz  "columns : "
    .asciz  "xpixels : "
    .asciz  "ypixels : "

    .section .bss
.Ldimensions:
    .skip   2 * FIELDS
.Ldigits:
    .skip   CAPACITY
.Llf:
    .skip   1

    .section .text
# Function:     _start
# Input:        stdout attached to a Linux terminal.
# Output:       Four labeled lines; exit 1 on ioctl, formatting or write error.
# Clobbers:     Process entry. Calls with aligned rsp and clear DF.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    leaq    .Ldimensions(%rip), %r12
    movq    %r12, %rdx
    movl    $TIOCGWINSZ, %esi
    movl    $1, %edi
    movl    $SYS_ioctl, %eax
    syscall
    testq   %rax, %rax
    js      .Lerror

    leaq    .Llabels(%rip), %r13
    movl    $FIELDS, %r14d
    movb    $10, .Llf(%rip)
.Lnext:
    movl    $1, %edi
    movq    %r13, %rsi
    .if     ARCHIVE
    movl    $STRIDE-1, %edx
    call    write_span
    .else
    call    print_stringz
    .endif
    testq   %rax, %rax
    js      .Lerror

    .if     ARCHIVE
    # DX:AX / BX yields quotient AX and remainder DX. Store backwards.
    movzwl  (%r12), %eax
    movl    $10, %ebx
    leaq    .Llf-1(%rip), %rdi
    std
.Ldigit:
    xorl    %edx, %edx
    divw    %bx
    xchgw   %ax, %dx
    addb    $48, %al
    stosb
    xchgw   %ax, %dx
    testw   %ax, %ax
    jnz     .Ldigit
    cld
    leaq    1(%rdi), %rsi
    leaq    .Llf(%rip), %rdx
    subq    %rsi, %rdx
    .else
    movzwl  (%r12), %edi
    leaq    .Ldigits(%rip), %rsi
    movl    $CAPACITY, %edx
    call    u64toa
    testq   %rax, %rax
    jnz     .Lerror
    .endif

    # Both paths right-align the digits immediately before LF.
    incq    %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    addq    $2, %r12
    addq    $STRIDE, %r13
    decl    %r14d
    jnz     .Lnext
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, . - _start

    .section .note.GNU-stack,"",@progbits
