# =============================================================================
# Project:      asm-linux-maintenance
# File:         bubblesort.s
# Author:       Agguro (original demonstration, 2012)
# Description:
#   Print the archived signed array before and after sorting, then report
#   comparisons and swaps. Decimal fields are 20 bytes plus a line feed.
#   The original two example datasets are selected by DESCENDING.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_WRITE, 1
    .equ    SYS_EXIT, 60
    .equ    STDOUT, 1
    .equ    EINTR, 4
    .equ    FIELD_BYTES, 20
    .equ    RADIX, 10

    .section .data
    .balign 8
.Lvalues:
    .if     DESCENDING
    .quad   9223372036854775807, 15421441199845202, 75, 15, 0
    .quad   -854, -7854, -48545825, -9223372036854775808
    .else
    .quad   154, 2144, 119, 98, 4, 520, 2, 75, 15, 0
    .quad   -85, -4, -78, -54, -485, -458, -25, -92, -233, 720
    .quad   368, 547, 758, 8, -233, 72, -36, 854, -775, 807
    .endif
    .equ    COUNT, (. - .Lvalues) / 8

    .section .rodata
.Lheading:
    .ascii  "Bubblesort Algorithm - Agguro 2012\nOptimization step: "
    .if     STEP == 0
    .ascii  "no optimization\n"
    .elseif STEP == 1
    .ascii  "n-th pass finds the n-th largest elements\n"
    .else
    .ascii  "no check after last swap\n"
    .endif
    .ascii  "The UNSORTED array:\n-------------------\n"
    .equ    HEADING_LEN, . - .Lheading
.Lsorted:
    .ascii  "\nThe SORTED array:\n-----------------\n"
    .equ    SORTED_LEN, . - .Lsorted
.Literations:
    .ascii  "\nNumber of iterations: "
    .equ    ITERATIONS_LEN, . - .Literations
.Lswaps:
    .ascii  "Number of swaps     : "
    .equ    SWAPS_LEN, . - .Lswaps
.Lnewline:
    .byte   10

    .section .text
# Function:     _start
#   Linux process entry, no arguments. The kernel supplies an aligned stack.
#   r12/r13 hold the counters across printing. Exit 0 or 1 on write failure.
    .global _start
    .type   _start, @function
_start:
    cld
    leaq    .Lheading(%rip), %rsi
    movl    $HEADING_LEN, %edx
    call    write_stdout
    call    show_array
    leaq    .Lvalues(%rip), %rdi
    movl    $COUNT, %esi
    call    bubble_sort
    movq    %rax, %r12
    movq    %rdx, %r13
    leaq    .Lsorted(%rip), %rsi
    movl    $SORTED_LEN, %edx
    call    write_stdout
    call    show_array
    leaq    .Literations(%rip), %rsi
    movl    $ITERATIONS_LEN, %edx
    call    write_stdout
    movq    %r12, %rdi
    call    print_integer
    leaq    .Lswaps(%rip), %rsi
    movl    $SWAPS_LEN, %edx
    call    write_stdout
    movq    %r13, %rdi
    call    print_integer
    leaq    .Lnewline(%rip), %rsi
    movl    $1, %edx
    call    write_stdout
    xorl    %edi, %edi
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

# Function:     show_array
#   Print the static dataset. No arguments or result; volatile registers and
#   flags clobbered. Preserve the caller's index register and align calls.
    .type   show_array, @function
show_array:
    .cfi_startproc
    pushq   %rbx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    xorl    %ebx, %ebx
.Lshow_next:
    leaq    .Lvalues(%rip), %rax
    movq    (%rax, %rbx, 8), %rdi
    call    print_integer
    incq    %rbx
    cmpq    $COUNT, %rbx
    jb      .Lshow_next
    popq    %rbx
    .cfi_adjust_cfa_offset -8
    .cfi_restore %rbx
    ret
    .cfi_endproc
    .size   show_array, .-show_array

# Function:     print_integer
#   rdi = signed integer. Print a right-aligned field; no result.
#   Clobbers volatile registers and flags. Reserve 24 bytes so the call
#   remains aligned. Divide the unsigned magnitude, including 2^63.
    .type   print_integer, @function
print_integer:
    .cfi_startproc
    subq    $24, %rsp
    .cfi_adjust_cfa_offset 24
    movq    %rdi, %r8
    movq    %rsp, %rdi
    movl    $FIELD_BYTES, %ecx
    movb    $32, %al
    rep stosb
    movb    $10, (%rdi)
    movq    %r8, %rax
    testq   %rax, %rax
    jns     .Lmagnitude
    negq    %rax
.Lmagnitude:
    movl    $RADIX, %ecx
.Ldigit:
    xorl    %edx, %edx
    divq    %rcx
    addb    $48, %dl
    decq    %rdi
    movb    %dl, (%rdi)
    testq   %rax, %rax
    jnz     .Ldigit
    testq   %r8, %r8
    jns     .Lfield
    movb    $45, -1(%rdi)
.Lfield:
    movq    %rsp, %rsi
    movl    $FIELD_BYTES+1, %edx
    call    write_stdout
    addq    $24, %rsp
    .cfi_adjust_cfa_offset -24
    ret
    .cfi_endproc
    .size   print_integer, .-print_integer

# Function:     write_stdout
#   Private: rsi = readable bytes, rdx = positive length. Consume short
#   writes, retry interruptions and exit on other errors or zero progress.
#   No result. Destroys rax, rcx, rdi, rsi, rdx, r11 and flags.
    .type   write_stdout, @function
write_stdout:
    movl    $STDOUT, %edi
.Lwrite_more:
    movl    $SYS_WRITE, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lwrite_more
    testq   %rax, %rax
    jle     .Lwrite_error
    addq    %rax, %rsi
    subq    %rax, %rdx
    jnz     .Lwrite_more
    ret
.Lwrite_error:
    movl    $1, %edi
    movl    $SYS_EXIT, %eax
    syscall
    .size   write_stdout, .-write_stdout
    .section .note.GNU-stack, "", @progbits
