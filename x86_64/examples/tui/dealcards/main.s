# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Deal one deck by duplicate rejection or compare three shuffles
#               of a fresh ordered deck. Timestamp samples are for illustration.
# Memory Layout:
#   Each card occupies one byte. Zero marks an unused slot in the archive deck.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    CARDS, 52
    .equ    ROW, 13
    .equ    SYS_EXIT, 60

    .section .bss
    .balign 16
.Ldeck:
    .skip   CARDS

    .if ARCHIVE
    .equ    MAX_DRAWS, 1048576
    .section .data
.Ldigits:
    .ascii  "00 "
.Lnewline:
    .byte   10
    .else
    .section .rodata
.Loriginal:
    .asciz  "Original Deck:\n"
.Lfisher:
    .asciz  "\nFisher-Yates Shuffle:\n"
.Lsattolo:
    .asciz  "\nSattolo Cycle (Every card moves):\n"
.Lmerge:
    .asciz  "\nMerge Shuffle (Recursive):\n"

# Macro:        show_deck
# Input:        Heading label and optional shuffle function. Aligned entry stack.
# Output:       Reset the deck before each demonstration and print four rows.
# Clobbers:     Volatile registers and flags. Branch to failure on write error.
    .macro show_deck heading, shuffle=
    leaq    \heading(%rip), %rsi
    movl    $1, %edi
    call    print_stringz
    testq   %rax, %rax
    js      .Lfailure
    call    .Lreset
    .ifnb \shuffle
    movl    $CARDS, %esi
    call    \shuffle
    .endif
    movl    $1, %edi
    leaq    .Ldeck(%rip), %rsi
    movl    $CARDS, %edx
    movl    $ROW, %ecx
    call    print_uint8array
    testq   %rax, %rax
    js      .Lfailure
    .endm
    .endif

    .section .text

# Function:     _start
# Input:        Linux process entry. No arguments. Live mode requires RDTSC.
# Output:       Exit 0 after writing the deck(s), 1 on write or draw failure.
# Clobbers:     All process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    .if ARCHIVE
    leaq    .Ldeck(%rip), %r12
    xorl    %r13d, %r13d                # Filled prefix length
    movl    $CARDS, %ebx
    xorl    %r8d, %r8d
.Ldraw:
    incl    %r8d
    cmpl    $MAX_DRAWS, %r8d            # A coarse clock may omit some residues
    ja      .Lfailure
    .ifdef TEST_TICK
    # Feed each shifted sample twice to exercise duplicate rejection.
    leal    -1(%r8), %eax
    shrl    $1, %eax
    shll    $3, %eax
    .else
    rdtsc
    .endif
    shrq    $3, %rax                    # Historical empirical shift
    xorb    %ah, %ah                    # Keep just timestamp bits 3 through 10
    idivb   %bl                         # AX is 0..255, quotient fits in AL
    testb   %ah, %ah
    jnz     .Lscan
    movb    %bl, %ah                    # Map remainder zero to the last card
.Lscan:
    movq    %r12, %rsi
.Lcompare:
    lodsb
    testb   %al, %al
    jz      .Lstore
    cmpb    %al, %ah
    je      .Ldraw
    jmp     .Lcompare
.Lstore:
    movb    %ah, -1(%rsi)
    incl    %r13d
    cmpl    $CARDS, %r13d
    jb      .Ldraw

    xorl    %r13d, %r13d
    movl    $10, %ebx
.Lprint:
    movzbl  (%r12, %r13), %eax
    xorl    %edx, %edx
    idivq   %rbx
    orb     $'0', %al
    orb     $'0', %dl
    movb    %al, .Ldigits(%rip)
    movb    %dl, .Ldigits+1(%rip)
    leaq    .Ldigits(%rip), %rsi
    movl    $3, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    incl    %r13d
    cmpl    $CARDS, %r13d
    jb      .Lprint
    leaq    .Lnewline(%rip), %rsi
    movl    $1, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    .else
    show_deck .Loriginal
    show_deck .Lfisher, fisher_yates_shuffle
    show_deck .Lsattolo, sattolo_shuffle
    show_deck .Lmerge, merge_shuffle
    .endif
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailure:
    movl    $1, %edi
.Lexit:
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

    .if !ARCHIVE
# Function:     .Lreset
# Input:        None. Return rdi pointing to the ordered byte deck.
# Clobbers:     rcx. Private leaf that writes all 52 slots.
    .type   .Lreset, @function
.Lreset:
    leaq    .Ldeck(%rip), %rdi
    movl    $CARDS, %ecx
.Lfill:
    movb    %cl, -1(%rdi, %rcx)
    loop    .Lfill
    ret
    .size   .Lreset, .-.Lreset
    .endif

    .section .note.GNU-stack,"",@progbits
