# =============================================================================
# Project:      asm-linux-maintenance
# File:         sudoku.s
# Description:  Validate and solve a nine-by-nine Sudoku by recursive search.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    CELLS, 81
    .equ    SIDE, 9
    .equ    BOX, 3
    .section .text

# Function:     solve_sudoku
# Input:        rdi = writable row-major array of 81 dwords, zero means blank.
# Output:       eax = 1 with the first solution, or 0 with original input intact
#               for an invalid or unsatisfiable puzzle.
# Clobbers:     SysV volatile registers and flags. No external dependencies.
    .global solve_sudoku
    .type   solve_sudoku, @function
solve_sudoku:
    .cfi_startproc
    pushq   %rbx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    xorl    %esi, %esi
.Lvalidate:
    movl    (%rdi,%rsi,4), %ebx
    testl   %ebx, %ebx
    jz      .Lnext
    cmpl    $SIDE, %ebx
    ja      .Linvalid
    # Temporarily remove each clue so it cannot collide with itself.
    movl    $0, (%rdi,%rsi,4)
    movl    %ebx, %ecx
    call    candidate_ok
    movl    %ebx, (%rdi,%rsi,4)
    testl   %eax, %eax
    jz      .Linvalid
.Lnext:
    incl    %esi
    cmpl    $CELLS, %esi
    jb      .Lvalidate
    xorl    %esi, %esi
    call    search_grid
    jmp     .Lreturn
.Linvalid:
    xorl    %eax, %eax
.Lreturn:
    popq    %rbx
    .cfi_restore %rbx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   solve_sudoku, .-solve_sudoku

# Function:     search_grid (private)
# Input:        rdi = validated board, esi = first index still to search.
# Output:       eax = 1 on success. Failed branches restore their blank.
# Clobbers:     volatile registers and flags. At most 81 trial frames.
    .type   search_grid, @function
search_grid:
    .cfi_startproc
.Lscan:
    cmpl    $CELLS, %esi
    je      .Lsolved
    cmpl    $0, (%rdi,%rsi,4)
    je      .Lblank
    incl    %esi
    jmp     .Lscan
.Lsolved:
    movl    $1, %eax
    ret
.Lblank:
    # Preserve the board address, current index and digit across recursion.
    # Three pushes leave rsp aligned before each nested call.
    .irp    reg, rbx, r12, r13
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    movq    %rdi, %rbx
    movl    %esi, %r12d
    movl    $1, %r13d
.Ltry:
    movq    %rbx, %rdi
    movl    %r12d, %esi
    movl    %r13d, %ecx
    call    candidate_ok
    testl   %eax, %eax
    jz      .Ladvance
    movl    %r13d, (%rbx,%r12,4)
    leal    1(%r12), %esi
    call    search_grid
    testl   %eax, %eax
    jnz     .Lunwind
    movl    $0, (%rbx,%r12,4)
.Ladvance:
    incl    %r13d
    cmpl    $SIDE, %r13d
    jbe     .Ltry
    xorl    %eax, %eax
.Lunwind:
    .irp    reg, r13, r12, rbx
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   search_grid, .-search_grid

# Function:     candidate_ok (private)
# Input:        rdi = board, esi = blank index, ecx = candidate in 1..9.
# Output:       eax = 1 if absent from row, column and box, otherwise zero.
# Clobbers:     rdx, r8-r11, flags. Retains rdi and rsi for both callers.
    .type   candidate_ok, @function
candidate_ok:
    .cfi_startproc
    movl    %esi, %eax
    xorl    %edx, %edx
    movl    $SIDE, %r8d
    divl    %r8d                        # eax = row, edx = column
    movl    %edx, %r9d
    imull   $SIDE, %eax, %r10d
    movl    %edx, %r11d
.Llines:
    cmpl    %ecx, (%rdi,%r10,4)
    je      .Lconflict
    cmpl    %ecx, (%rdi,%r11,4)
    je      .Lconflict
    incl    %r10d
    addl    $SIDE, %r11d
    decl    %r8d
    jnz     .Llines

    # Box origin in cells = 27 * floor(row/3) + 3 * floor(column/3).
    movl    $BOX, %r8d
    xorl    %edx, %edx
    divl    %r8d
    imull   $27, %eax, %r10d
    movl    %r9d, %eax
    xorl    %edx, %edx
    divl    %r8d
    imull   $BOX, %eax, %eax
    addl    %eax, %r10d
.Lbox:
    cmpl    %ecx, (%rdi,%r10,4)
    je      .Lconflict
    cmpl    %ecx, 4(%rdi,%r10,4)
    je      .Lconflict
    cmpl    %ecx, 8(%rdi,%r10,4)
    je      .Lconflict
    addl    $SIDE, %r10d
    decl    %r8d
    jnz     .Lbox
    movl    $1, %eax
    ret
.Lconflict:
    xorl    %eax, %eax
    ret
    .cfi_endproc
    .size   candidate_ok, .-candidate_ok

    .section .note.GNU-stack,"",@progbits
