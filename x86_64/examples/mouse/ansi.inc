# =============================================================================
# Project:      asm-linux-maintenance
# File:         ansi.inc
# Description:  Assemble fixed 80 by 24 terminal frames before writing them.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    interface, 1
    .section .rodata
hide:
    .ascii  "\033[2J\033[H\033[?25l"
    .equ    hide_len, .-hide
restore:
    .ascii  "\033[0m\033[2J\033[H\033[?25h"
    .equ    restore_len, .-restore
    .section .bss
frame:
    .skip   4096                        # At most 40 rows of 38 cells + CSI codes

    .section .text
    .macro  end_ui
    movl    $1, %edi
    leaq    restore(%rip), %rsi
    movl    $restore_len, %edx
    call    write_span
    .endm
    .macro  on_key
    cmpb    $4, key(%rip)
    je      .Lquit
    .endm
    .macro  flush_frame
    leaq    frame(%rip), %rsi
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbroken
    .endm
    .macro  append text
    leaq    \text(%rip), %rsi
    movl    $\text\()_len, %ecx
    rep movsb
    .endm

# Input:        eax = unsigned integer, rdi = destination with ten free bytes.
# Output:       Advance rdi past the decimal digits.
# Clobbers:     rax, rcx, rdx and flags. Balance the sentinel before leaving.
    .macro  decimal
    movl    $10, %ecx
    pushq   $-1
1:
    xorl    %edx, %edx
    divl    %ecx
    addb    $48, %dl
    pushq   %rdx
    testl   %eax, %eax
    jne     1b
2:
    popq    %rax
    testl   %eax, %eax
    js      3f
    stosb
    jmp     2b
3:
    .endm

# Input:        row and column in constants or r8d..r14d. Append to rdi.
# Clobbers:     rax, rcx, rdx and flags.
    .macro  cursor row, col
    movw    $0x5b1b, (%rdi)
    addq    $2, %rdi
    movl    \row, %eax
    decimal
    movb    $59, %al
    stosb
    movl    \col, %eax
    decimal
    movb    $72, %al
    stosb
    .endm

# Input:        r8d = top, r9d = left. Emit ten rows into rdi.
# Clobbers:     rax, rcx, rdx, r10, r11, flags.
    .macro  box width
    movl    %r8d, %r10d
    xorl    %r11d, %r11d
.Lrow:
    cursor  %r10d, %r9d
    movl    $\width-2, %ecx
    testl   %r11d, %r11d
    jz      .Ledge
    cmpl    $9, %r11d
    je      .Ledge
    movb    $124, %al
    stosb
    movb    $32, %al
    rep stosb
    movb    $124, %al
    jmp     .Llast
.Ledge:
    movb    $43, %al
    stosb
    movb    $45, %al
    rep stosb
    movb    $43, %al
.Llast:
    stosb
    incl    %r10d
    incl    %r11d
    cmpl    $10, %r11d
    jb      .Lrow
    .endm
