# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print the archived Sudoku before and after in-place solution.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    STDOUT, 1
    .equ    SYS_exit, 60
    .equ    BOARD_BYTES, 723

    .section .rodata
.Ltitle:
    .ascii  "********************************\n"
    .ascii  "        Sudoku Solver\n"
    .ascii  "********************************\n\n"
    .equ    TITLE_LEN, .-.Ltitle
.Lfailure:
    .ascii  "No solution exists for the given Sudoku\n\n"
    .equ    FAILURE_LEN, .-.Lfailure

    .section .data
    .balign 4
.Lgrid:
    .long   0,9,0,0,0,0,8,5,3
    .long   0,0,0,8,0,0,0,0,4
    .long   0,0,8,2,0,3,0,6,9
    .long   5,7,4,0,0,2,0,0,0
    .long   0,0,0,0,0,0,0,0,0
    .long   0,0,0,9,0,0,6,4,7
    .long   9,4,0,1,0,8,5,0,0
    .long   7,0,0,0,0,6,0,0,0
    .long   6,8,2,0,0,0,0,9,0

    .section .bss
.Lboard:
    .skip   BOARD_BYTES

    .section .text

# Function:     _start
# Input:        Linux process entry with aligned stack, no arguments.
# Output:       Boards on stdout. Exit 0 solved, 1 unsolved, 2 output failure.
# Clobbers:     Volatile registers and flags. No return to caller.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    movl    $STDOUT, %edi
    leaq    .Ltitle(%rip), %rsi
    movl    $TITLE_LEN, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    call    print_grid
    testq   %rax, %rax
    js      .Lerror
    leaq    .Lgrid(%rip), %rdi
    call    solve_sudoku
    testl   %eax, %eax
    jz      .Lunsolved
    call    print_grid
    testq   %rax, %rax
    js      .Lerror
    xorl    %edi, %edi
    jmp     .Lexit
.Lunsolved:
    movl    $STDOUT, %edi
    leaq    .Lfailure(%rip), %rsi
    movl    $FAILURE_LEN, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    movl    $1, %edi
    jmp     .Lexit
.Lerror:
    movl    $2, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

# Function:     print_grid (private)
# Input:        Process-local grid, each dword 0..9.
# Output:       Render nine rows and ten rules; rax = bytes or negative errno.
# Clobbers:     Volatile registers and flags. Tail calls write_span with DF clear.
    .type   print_grid, @function
print_grid:
    .cfi_startproc
    leaq    .Lboard(%rip), %rdi
    leaq    .Lgrid(%rip), %rsi
    movl    $9, %r8d
.Lrule:
    movb    $'-', %al
    movl    $37, %ecx
    rep stosb
    movb    $10, %al
    stosb
    testl   %r8d, %r8d
    jz      .Lend
    movb    $'|', %al
    stosb
    movl    $9, %ecx
.Lcell:
    movl    (%rsi), %eax
    addq    $4, %rsi
    testl   %eax, %eax
    jz      .Lblank
    addb    $'0', %al
    jmp     .Lemit
.Lblank:
    movb    $32, %al
.Lemit:
    shll    $8, %eax
    orl     $0x7c200020, %eax           # Little endian: space, char, space, bar
    stosl
    decl    %ecx
    jnz     .Lcell
    movb    $10, %al
    stosb
    decl    %r8d
    jmp     .Lrule
.Lend:
    movb    $10, %al
    stosb
    movl    $STDOUT, %edi
    leaq    .Lboard(%rip), %rsi
    movl    $BOARD_BYTES, %edx
    jmp     write_span
    .cfi_endproc
    .size   print_grid, .-print_grid

    .section .note.GNU-stack,"",@progbits
