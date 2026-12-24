# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Construct a sectionless ELF64 executable with one RX segment.
# Architecture: x86_64 | Linux process entry | AT&T Syntax
# =============================================================================
# Adapted from http://www.muppetlabs.com/~breadbox/software/tiny/teensy.html
# and http://blog.markloiseau.com/2012/05/tiny-64-bit-elf-executables/

    .section .text
    .global image
image:
    .ascii  "\177ELF"
    .byte   2, 1, 1, 0                 # ELF64, little-endian, current, SysV
    .zero   8
    .short  2, 62                      # ET_EXEC, EM_X86_64
    .long   1
    .quad   _start
    .quad   segment-image
    .quad   0                          # No section table
    .long   0
    .short  segment-image, _start-segment, 1
    .short  0, 0, 0
segment:
    .long   1, 5                       # PT_LOAD with PF_R | PF_X
    .quad   0                          # Include the headers in the mapping.
    .quad   image, image
    .quad   end-image, end-image
    .quad   0x200000                   # 2 MiB alignment

    .global _start
    .type   _start, @function
_start:
    .ifdef  separate
    movq    $message_len, %rdx
    movabsq $message, %rsi
    movl    $1, %edi
    movl    $1, %eax
    syscall
    xorq    %rdi, %rdi
    movl    $60, %eax
    syscall
    .else
    xorq    %rax, %rax
    movl    $1, %edi
    movl    $message, %esi
    movl    $message_len, %edx
    incq    %rax
.Linvoke:
    syscall
    xorl    %edi, %edi
    pushq   $60                         # Replace the entire syscall number even
    popq    %rax                        # when write left a negative error in rax.
    jmp     .Linvoke
    .endif
    .size   _start, .-_start
message:
    .ascii  "Hello, world!\n"
    .equ    message_len, .-message
end:
    .section .note.GNU-stack,"",@progbits
