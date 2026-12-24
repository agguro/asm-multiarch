# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show direct pointer keys and replacement in a GLib hash table.
# Source:       https://github.com/steshaw/gtk-examples (archive attribution)
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lformat:
    .asciz  "%p : %s %s %s\n"
.Larrow:
    .asciz  "=>"
.Lfred:
    .asciz  "Fred"
.Lmary:
    .asciz  "Mary"
.Lsue:
    .asciz  "Sue"
.Ljohn:
    .asciz  "John"
.Lshelley:
    .asciz  "Shelley"
.Lmarkus:
    .asciz  "Markus"
.Lrenato:
    .asciz  "Renato"
.Lboring:
    .asciz  "Boring"
.Lshifty:
    .asciz  "Shifty"
.Lnice:
    .asciz  "Nice"
.Lstrange:
    .asciz  "Strange"
.Labnormal:
    .asciz  "Abnormal"
.Labsent:
    .asciz  "Absent minded"
.Lparanoid:
    .asciz  "Paranoid"
.Lsmart:
    .asciz  "Smart"
.Lintelligent:
    .asciz  "Intelligent"
.Lstubby:
    .asciz  "Stubby toes"

    .section .data.rel.ro, "aw", @progbits
    .balign 8
.Lpairs:
    .quad   .Lfred, .Lboring
    .quad   .Lmary, .Lshifty
    .quad   .Lsue, .Lnice
    .quad   .Ljohn, .Lstrange
    .quad   .Lshelley, .Labnormal
    .quad   .Lmarkus, .Labsent
    .quad   .Lrenato, .Lparanoid
    .quad   .Lrenato, .Lsmart
    .quad   .Lrenato, .Lintelligent
    .quad   .Lrenato, .Lstubby
    .quad   0

    .section .text

# Function:     _start
# Input:        Linux process entry. No arguments.
# Output:       Print the final pairs in GLib traversal order and exit 0.
# Clobbers:     Process registers and flags. No return. The table borrows
#               static key and value strings, so only its storage is freed.
    .global _start
    .type   _start, @function
_start:
    movq    g_direct_hash@GOTPCREL(%rip), %rdi
    movq    g_direct_equal@GOTPCREL(%rip), %rsi
    call    g_hash_table_new@PLT
    movq    %rax, %r12
    leaq    .Lpairs(%rip), %r13
.Linsert:
    movq    (%r13), %rsi
    testq   %rsi, %rsi
    jz      .Lvisit
    movq    %r12, %rdi
    movq    8(%r13), %rdx
    call    g_hash_table_insert@PLT     # Same Renato address replaces its value
    addq    $16, %r13
    jmp     .Linsert
.Lvisit:
    movq    %r12, %rdi
    leaq    .Lprint_pair(%rip), %rsi
    leaq    .Larrow(%rip), %rdx
    call    g_hash_table_foreach@PLT
    movq    %r12, %rdi
    call    g_hash_table_destroy@PLT
    xorl    %edi, %edi
    call    exit@PLT
    .size   _start, .-_start

# Function:     .Lprint_pair
# Input:        GHFunc callback receives borrowed key, value and arrow strings
#               in rdi, rsi and rdx. Print the key as both address and text.
# Output:       One stdout line. Void return.
# Clobbers:     SysV caller-saved registers and flags.
    .type   .Lprint_pair, @function
.Lprint_pair:
    movq    %rsi, %r8
    movq    %rdx, %rcx
    movq    %rdi, %rdx
    movq    %rdi, %rsi
    leaq    .Lformat(%rip), %rdi
    xorl    %eax, %eax                  # No vector arguments to variadic g_print
    jmp     g_print@PLT                 # Tail call on the callback's return frame
    .size   .Lprint_pair, .-.Lprint_pair

    .section .note.GNU-stack,"",@progbits
