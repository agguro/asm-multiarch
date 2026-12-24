// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Construct a sectionless ELF64 executable with one RX segment.
// Architecture: AArch64 | Armv8-A Linux LP64 process entry
// =============================================================================
// Adapted from http://www.muppetlabs.com/~breadbox/software/tiny/teensy.html
// and http://blog.markloiseau.com/2012/05/tiny-64-bit-elf-executables/

    .include "linux.inc"
    .section .text
    .global image
image:
    .ascii  "\177ELF"
    .byte   2, 1, 1, 0                 // ELF64, little-endian, current, SysV
    .zero   8
    .short  2, 183                      // ET_EXEC, EM_AARCH64
    .long   1
    .quad   _start
    .quad   segment-image
    .quad   0                          // No section table
    .long   0
    .short  segment-image, _start-segment, 1
    .short  0, 0, 0
segment:
    .long   1, 5                       // PT_LOAD with PF_R | PF_X
    .quad   0                          // Include the headers in the mapping.
    .quad   image, image
    .quad   end-image, end-image
    .quad   0x200000                   // 2 MiB alignment

    // Linux entry ignores the stack. Consume x0-x2 and x8, then exit
    // unconditionally, even if stdout returned a negative errno.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #STDOUT
    adr     x1, message
    mov     x2, #MESSAGE_LEN
    mov     x8, #SYS_WRITE
.Linvoke:
    svc     #0
    mov     x0, #0
    mov     x8, #SYS_EXIT
    .ifdef  separate
    svc     #0
    .else
    b       .Linvoke
    .endif
    .size   _start, .-_start
message:
    .ascii  "Hello, world!\n"
    .equ    MESSAGE_LEN, .-message
end:
    .section .note.GNU-stack,"",%progbits
