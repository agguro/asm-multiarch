# =============================================================================
# Project:      asm-linux-maintenance
# File:         strlen.s
# Description:
#   Find a byte string's length using aligned quadwords and the zero-byte
#   subtraction trick. Preserve the existing no-stack, volatile-register ABI.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     strlen
# Input:        rdi = readable NUL-terminated bytes, any alignment.
# Output:       rax = byte count excluding NUL. No error return.
# Clobbers:     rcx, rdx, r8, r9, rflags. No writes or stack frame.
#   May read past the NUL within the same aligned word, never into the next
#   page. Do not use for device memory or unterminated buffers.
    .global strlen
    .type   strlen, @function
strlen:
    .cfi_startproc
    movq    %rdi, %rax

    # Scan up to the nearest 8-byte boundary. A quadword loaded there
    # cannot straddle a 4 KiB page boundary.
.Lalign:
    testq   $7, %rax
    jz      .Lmasks
    cmpb    $0, (%rax)
    je      .Llength
    incq    %rax
    jmp     .Lalign

.Lmasks:
    movabsq $0x0101010101010101, %r8
    movabsq $0x8080808080808080, %r9

.Lword:
    # (x - 0x01...) & ~x & 0x80... marks zero bytes. A borrow may also
    # mark a later 0x01 byte; the least significant hit is always correct.
    movq    (%rax), %rdx
    movq    %rdx, %rcx
    subq    %r8, %rcx
    notq    %rdx
    andq    %rdx, %rcx
    andq    %r9, %rcx
    jnz     .Lhit
    addq    $8, %rax
    jmp     .Lword

.Lhit:
    bsfq    %rcx, %rcx
    shrq    $3, %rcx                # Bit index to byte index, little endian
    addq    %rcx, %rax
.Llength:
    subq    %rdi, %rax
    ret
    .cfi_endproc
    .size   strlen, .-strlen
    .section .note.GNU-stack, "", @progbits
