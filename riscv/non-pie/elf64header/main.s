# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Construct a sectionless ELF64 executable with one RX segment.
# Architecture: RISC-V 64 | RV64GC Linux LP64D process entry
# =============================================================================
# Adapted from http://www.muppetlabs.com/~breadbox/software/tiny/teensy.html
# and http://blog.markloiseau.com/2012/05/tiny-64-bit-elf-executables/

    .include "linux.inc"
    .section .text
    .global image
image:
    .ascii  "\177ELF"
    .byte   2, 1, 1, 0              # ELF64, little-endian, current, SysV
    .zero   8
    .short  2, 243                  # ET_EXEC, EM_RISCV
    .long   1
    .quad   _start
    .quad   segment-image
    .quad   0                       # No section table
    .long   4                       # Double-float ABI, no compressed code
    .short  segment-image, _start-segment, 1
    .short  0, 0, 0
segment:
    .long   1, 5                    # PT_LOAD with PF_R | PF_X
    .quad   0                       # Include the headers in the mapping.
    .quad   image, image
    .quad   end-image, end-image
    .quad   0x200000                # 2 MiB alignment

# Linux entry ignores the stack. Consume a0-a2 and a7, then exit
# unconditionally, even if stdout returned a negative errno.
    .option norvc
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, message
    li      a2, 14                  # Thirteen characters and LF
    li      a7, SYS_WRITE
.Linvoke:
    ecall
    li      a0, 0
    li      a7, SYS_EXIT
    .ifdef  separate
    ecall
    .else
    j       .Linvoke
    .endif
    .size   _start, .-_start
message:
    .ascii  "Hello, world!\n"
end:
    .section .note.GNU-stack,"",@progbits
