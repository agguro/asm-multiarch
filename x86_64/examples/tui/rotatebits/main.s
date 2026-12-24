# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Compare significant-word rotation with signed field rotation.
# Reference:    Hacker's Delight (leading zeros in the archive algorithm).
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60
    .section .bss
.Lbits:
    .skip   65

    .if     ARCHIVE
    .equ    VALUE, 10856
    .section .text

# Function:     show_bits
# Input:        rdi = unsigned value.
# Output:       64 binary digits and LF on stdout; rax = count or -errno.
# Clobbers:     Volatile registers, flags and private .Lbits. Tail call.
    .type   show_bits, @function
show_bits:
    .cfi_startproc
    leaq    .Lbits(%rip), %rsi
    movq    %rsi, %r8
    movl    $64, %ecx
.Ldigit:
    xorl    %edx, %edx
    rclq    $1, %rdi                     # Send next high bit to carry
    adcb    $48, %dl                     # Add carry to ASCII zero
    movb    %dl, (%r8)
    incq    %r8
    loop    .Ldigit
    movb    $10, (%r8)
    movl    $65, %edx
    movl    $1, %edi
    jmp     write_span
    .cfi_endproc
    .size   show_bits, . - show_bits
    .else
    .equ    VALUE, 0xff64
    .equ    WIDTH, 6
    .section .rodata
.Loriginal:
    .asciz  "Original:       "
.Lleft:
    .asciz  "\nRotate 3 Left:  "
.Lright:
    .asciz  "\nRotate 2 Right: "
.Lnewline:
    .asciz  "\n"

    .macro label_text address
    leaq    \address(%rip), %rsi
    movl    $1, %edi
    call    print_stringz
    testq   %rax, %rax
    js      .Lerror
    .endm

    .section .text
# Function:     show_bits
# Input:        rdi = value with a six-bit signed field.
# Output:       Low six bits on stdout; rax = count or -errno.
# Clobbers:     Volatile registers, flags and private .Lbits.
    .type   show_bits, @function
show_bits:
    .cfi_startproc
    subq    $8, %rsp
    .cfi_adjust_cfa_offset 8
    movl    $WIDTH, %edx
    leaq    .Lbits(%rip), %rsi
    call    u64tobin
    addq    $8, %rsp
    .cfi_adjust_cfa_offset -8
    movq    %rax, %rsi
    movl    $1, %edi
    jmp     print_stringz
    .cfi_endproc
    .size   show_bits, . - show_bits
    .endif

# Function:     _start
# Input:        Fixed historical example value.
# Output:       Binary lines on stdout, exit 1 on write failure.
# Clobbers:     Process entry. Initial rsp stays aligned.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .if     !ARCHIVE
    label_text .Loriginal
    .endif
    movl    $VALUE, %edi
    call    show_bits
    testq   %rax, %rax
    js      .Lerror

    .if     ARCHIVE
    movl    $VALUE, %edi
    call    rotateLeft
    .else
    label_text .Lleft
    movl    $VALUE, %edi
    movl    $WIDTH, %esi
    movl    $3, %edx
    call    srol
    movq    %rax, %rdi
    call    show_bits
    testq   %rax, %rax
    js      .Lerror

    # Start again from VALUE, not the result of the left rotation.
    label_text .Lright
    movl    $VALUE, %edi
    movl    $WIDTH, %esi
    movl    $2, %edx
    call    sror
    .endif
    movq    %rax, %rdi
    call    show_bits
    testq   %rax, %rax
    js      .Lerror
    .if     !ARCHIVE
    label_text .Lnewline
    .endif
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
