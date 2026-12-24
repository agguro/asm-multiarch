# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Build, query, reverse and sort a GLib singly linked list.
# Source:       https://github.com/steshaw/gtk-examples (archive attribution)
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lfred:
    .asciz  "Fred"
.Lsusie:
    .asciz  "Susie"
.Lfrank:
    .asciz  "Frank"
.Lwilma:
    .asciz  "Wilma"
.Lmary:
    .asciz  "Mary"
.Ljoe:
    .asciz  "Joe"
.Lmike:
    .asciz  "Mike"
.Ltyler:
    .asciz  "Tyler"
.Lamy:
    .asciz  "Amy"
.Lzoe:
    .asciz  "Zoe"
.Loriginal:
    .asciz  "original list\n-------------\n"
.Lreverse:
    .asciz  "\nreversing list\n--------------\n"
.Lsorted:
    .asciz  "\nsorted list\n-----------\n"
.Ldescending:
    .asciz  "\nreverse sorted list\n-------------------\n"
.Lmissing:
    .asciz  "not found.\n"
.Lfound:
    .asciz  "found at %p.\n"
.Litem:
    .asciz  "%s \n"
.Lnewline:
    .asciz  "\n"
.Lquery:
    .asciz  "looking up %s : "

    .section .text

# Inline list operations keep the current head in callee-saved r12.
    .macro insert operation, name
    movq    %r12, %rdi
    leaq    \name(%rip), %rsi
    call    \operation@PLT
    movq    %rax, %r12
    .endm

# Literal headings have no vector arguments to variadic g_print.
    .macro heading text
    leaq    \text(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT
    .endm

# Function:     _start
# Input:        Linux process entry. No arguments.
# Output:       Four list displays and four lookup results, then exit 0.
# Clobbers:     Process registers and flags. No return. Free only the list
#               nodes because all names reside in static read-only storage.
    .global _start
    .type   _start, @function
_start:
    xorl    %r12d, %r12d
    insert  g_slist_append, .Lfred
    insert  g_slist_append, .Lsusie
    insert  g_slist_append, .Lfrank
    insert  g_slist_append, .Lwilma
    insert  g_slist_prepend, .Ljoe
    movl    $2, %edx
    insert  g_slist_insert, .Lmary

    # These two extrema bracket even the unsorted middle of the list.
    leaq    .Lcompare(%rip), %rdx
    insert  g_slist_insert_sorted, .Lamy
    leaq    .Lcompare(%rip), %rdx
    insert  g_slist_insert_sorted, .Lzoe
    heading .Loriginal
    movq    %r12, %rdi
    call    .Ldisplay
    heading .Lnewline

    .irp    name, .Lmike, .Lmary, .Lfred, .Ltyler
    movq    %r12, %rdi
    leaq    \name(%rip), %rsi
    call    .Llookup
    .endr

    heading .Lreverse
    movq    %r12, %rdi
    call    g_slist_reverse@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    call    .Ldisplay

    heading .Lsorted
    movq    %r12, %rdi
    leaq    .Lcompare(%rip), %rsi
    call    g_slist_sort@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    call    .Ldisplay

    heading .Ldescending
    movq    %r12, %rdi
    leaq    .Lreverse_compare(%rip), %rsi
    call    g_slist_sort@PLT
    movq    %rax, %r12
    movq    %rax, %rdi
    call    .Ldisplay
    movq    %r12, %rdi
    call    g_slist_free@PLT
    xorl    %edi, %edi
    call    exit@PLT
    .size   _start, .-_start

# Function:     .Llookup
# Input:        rdi = list head, rsi = borrowed name pointer.
# Output:       Print matching node address or missing message. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   .Llookup, @function
.Llookup:
    subq    $24, %rsp                   # Preserve both pointers across g_print
    movq    %rdi, (%rsp)
    movq    %rsi, 8(%rsp)
    leaq    .Lquery(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT
    movq    (%rsp), %rdi
    movq    8(%rsp), %rsi
    call    g_slist_find@PLT
    leaq    .Lmissing(%rip), %rdi
    testq   %rax, %rax
    jz      .Lreport
    movq    %rax, %rsi
    leaq    .Lfound(%rip), %rdi
.Lreport:
    addq    $24, %rsp
    xorl    %eax, %eax
    jmp     g_print@PLT
    .size   .Llookup, .-.Llookup

# Function:     .Ldisplay
# Input:        rdi = borrowed list head.
# Output:       Print each name via indexed retrieval. Void return.
# Clobbers:     SysV volatile registers and flags.
    .type   .Ldisplay, @function
.Ldisplay:
    pushq   %r12
    pushq   %rbx
    subq    $8, %rsp
    movq    %rdi, %r12
    xorl    %ebx, %ebx
.Lnth:
    movq    %r12, %rdi
    movl    %ebx, %esi                  # Neither call must preserve esi
    call    g_slist_nth@PLT
    testq   %rax, %rax
    jz      .Ldone
    movq    (%rax), %rsi                # GSList.data is the first field
    leaq    .Litem(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT
    incl    %ebx
    jmp     .Lnth
.Ldone:
    addq    $8, %rsp
    popq    %rbx
    popq    %r12
    ret
    .size   .Ldisplay, .-.Ldisplay

# Functions:    .Lreverse_compare and .Lcompare
# Input:        GCompareFunc receives two borrowed strings in rdi and rsi.
# Output:       Signed strcmp ordering in eax, reversed by swapping operands.
# Clobbers:     SysV volatile registers and flags. Tail call preserves alignment.
    .type   .Lreverse_compare, @function
.Lreverse_compare:
    xorq    %rsi, %rdi
    xorq    %rdi, %rsi
    xorq    %rsi, %rdi
    .size   .Lreverse_compare, .-.Lreverse_compare
    .type   .Lcompare, @function
.Lcompare:
    jmp     strcmp@PLT
    .size   .Lcompare, .-.Lcompare

    .section .note.GNU-stack,"",@progbits
