# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Look up a key and stop a balanced tree walk after four visits.
# Source:       https://github.com/steshaw/gtk-examples (archive attribution)
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
    .equ    NNODES, 4
.Lfred:
    .asciz  "Fred"
.Lloud:
    .asciz  "Loud"
.Lmary:
    .asciz  "Mary"
.Lobnoxious:
    .asciz  "Obnoxious"
.Lsue:
    .asciz  "Sue"
.Ldrunk:
    .asciz  "Drunk"
.Ljohn:
    .asciz  "John"
.Lquiet:
    .asciz  "Quiet"
.Lshelley:
    .asciz  "Shelley"
.Lcivil:
    .asciz  "Civil"
.Lmark:
    .asciz  "Mark"
.Lstrange:
    .asciz  "Strange"
.Lrenato:
    .asciz  "Renato"
.Lmighty:
    .asciz  "Mighty"
.Llookup:
    .asciz  "Looking up %s => value %s\n"
.Lheight:
    .asciz  "Tree height: %d\n"
.Lnodes:
    .asciz  "Tree nodes: %d\n"
.Lheading:
    .asciz  "Tree:\n"
.Lnode:
    .asciz  "key: %s %s value: %s\n"
.Larrow:
    .asciz  "=>"

    .section .bss
.Lvisited:
    .skip   1

    .section .text

# Inline insertion uses the process-owned tree in r12 and static strings.
    .macro insert key, value
    movq    %r12, %rdi
    leaq    \key(%rip), %rsi
    leaq    \value(%rip), %rdx
    call    g_tree_insert@PLT
    .endm

# Function:     _start
# Input:        Linux process entry. No arguments.
# Output:       Lookup, tree statistics and first four sorted nodes on stdout.
#               Exit 1 if the expected lookup fails, otherwise 0.
# Clobbers:     Process registers and flags. No return. Destroy the tree on
#               either path. Strings remain owned by the executable.
    .global _start
    .type   _start, @function
_start:
    movq    strcmp@GOTPCREL(%rip), %rdi  # GCompareFunc uses the same pointer ABI
    call    g_tree_new@PLT
    movq    %rax, %r12
    insert  .Lfred, .Lloud
    insert  .Lmary, .Lobnoxious
    insert  .Lsue, .Ldrunk
    insert  .Ljohn, .Lquiet
    insert  .Lshelley, .Lcivil
    insert  .Lmark, .Lstrange
    insert  .Lrenato, .Lmighty

    movl    $1, %ebx
    movq    %r12, %rdi
    leaq    .Lfred(%rip), %rsi
    call    g_tree_lookup@PLT
    testq   %rax, %rax
    jz      .Ldestroy
    movq    %rax, %rdx
    leaq    .Lfred(%rip), %rsi          # Lookup may overwrite volatile rsi
    leaq    .Llookup(%rip), %rdi
    xorl    %eax, %eax                   # No vector arguments to g_print
    call    g_print@PLT

    movq    %r12, %rdi
    call    g_tree_height@PLT
    movl    %eax, %esi
    leaq    .Lheight(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT
    movq    %r12, %rdi
    call    g_tree_nnodes@PLT
    movl    %eax, %esi
    leaq    .Lnodes(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT
    leaq    .Lheading(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT

    movq    %r12, %rdi
    leaq    .Ldisplay(%rip), %rsi
    leaq    .Larrow(%rip), %rdx
    call    g_tree_foreach@PLT
    xorl    %ebx, %ebx
.Ldestroy:
    movq    %r12, %rdi
    call    g_tree_destroy@PLT
    movl    %ebx, %edi
    call    exit@PLT
    .size   _start, .-_start

# Function:     .Ldisplay
# Input:        GTraverseFunc receives borrowed key, value and arrow strings
#               in rdi, rsi and rdx. The arrow remains the third print argument.
# Output:       Print one node, increment the visit count and return true
#               in eax on the fourth visit to stop this single traversal.
# Clobbers:     SysV caller-saved registers and flags.
    .type   .Ldisplay, @function
.Ldisplay:
    subq    $8, %rsp
    movq    %rsi, %rcx
    movq    %rdi, %rsi
    leaq    .Lnode(%rip), %rdi
    xorl    %eax, %eax
    call    g_print@PLT
    addq    $8, %rsp
    xorl    %eax, %eax
    incb    .Lvisited(%rip)
    cmpb    $NNODES, .Lvisited(%rip)
    setae   %al
    ret
    .size   .Ldisplay, .-.Ldisplay

    .section .note.GNU-stack,"",@progbits
