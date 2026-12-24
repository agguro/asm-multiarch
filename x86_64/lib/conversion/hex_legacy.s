# =============================================================================
# Project:      asm-linux-maintenance
# File:         hex_legacy.s
# Description:  Branchless hexadecimal character generation by nibble adjustment.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# The input nibble is in bits 4..7. Adding six exposes A..F as a carry
# into the high byte. For those digits subtract nine and select prefix 4.
    .macro hex_byte pair, low, high
    addw    $0x60, \pair
    shrb    $4, \low
    subb    $6, \low
    andb    $15, \low
    subb    \high, \low
    shlb    $3, \high
    subb    \high, \low
    addb    $0x18, \high
    shlb    $1, \high
    orb     \high, \low
    .endm

# Function:     nibblebin2hexascii
# Input:        Low four bits of dil.
# Output:       rax = one uppercase ASCII digit.
# Clobbers:     flags only. Leaf without memory access.
    .global nibblebin2hexascii
    .type   nibblebin2hexascii, @function
nibblebin2hexascii:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax
    shlw    $4, %ax
    hex_byte %ax, %al, %ah
    xorb    %ah, %ah
    ret
    .cfi_endproc
    .size   nibblebin2hexascii, .-nibblebin2hexascii

# Function:     bytebin2hexascii
# Input:        dil = unsigned byte.
# Output:       rax = two uppercase ASCII digits, first in ah.
# Clobbers:     flags only. Saves rdx in eight stack bytes.
    .global bytebin2hexascii
    .type   bytebin2hexascii, @function
bytebin2hexascii:
    .cfi_startproc
    pushq   %rdx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rdx, -16
    movzbl  %dil, %eax
    xorl    %edx, %edx
    rolw    $4, %ax
    movb    %al, %dl                    # Units now occupy bits 4..7 of dx
    shrw    $4, %ax
    andb    $0xf0, %al
    hex_byte %ax, %al, %ah
    hex_byte %dx, %dl, %dh
    movb    %al, %ah
    movb    %dl, %al
    popq    %rdx
    .cfi_restore %rdx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   bytebin2hexascii, .-bytebin2hexascii

# Function:     wordbin2hexascii
# Input:        di = unsigned word.
# Output:       eax = four uppercase digits, units in al.
# Clobbers:     flags only. Saves rbx and rcx in sixteen stack bytes.
    .global wordbin2hexascii
    .type   wordbin2hexascii, @function
wordbin2hexascii:
    .cfi_startproc
    pushq   %rbx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    pushq   %rcx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rcx, -24
    movzwl  %di, %eax
    rorq    $8, %rax                    # Separate the high pair first
    rolw    $4, %ax
    shrb    $4, %al
    rolq    $16, %rax
    shrw    $4, %ax
    shrb    $4, %al
    movl    $0x06060606, %ebx
    movl    $0xf0f0f0f0, %ecx
    addl    %ebx, %eax
    andl    %eax, %ecx                  # Per-byte carries select letters
    subl    %ebx, %eax
    shrl    $1, %ecx
    subl    %ecx, %eax
    shrl    $3, %ecx
    subl    %ecx, %eax
    shrl    $1, %ebx
    addl    %ecx, %ebx
    shll    $4, %ebx
    orl     %ebx, %eax
    popq    %rcx
    .cfi_restore %rcx
    .cfi_adjust_cfa_offset -8
    popq    %rbx
    .cfi_restore %rbx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   wordbin2hexascii, .-wordbin2hexascii

# Spread one zero-extended dword of raw nibbles into eight bytes.
    .macro spread value, scratch
    movq    \value, \scratch
    shlq    $16, \scratch
    orq     \scratch, \value
    movabsq $0x0000ffff0000ffff, %rcx
    andq    %rcx, \value
    movq    \value, \scratch
    shlq    $8, \scratch
    orq     \scratch, \value
    movabsq $0x00ff00ff00ff00ff, %rcx
    andq    %rcx, \value
    movq    \value, \scratch
    shlq    $4, \scratch
    orq     \scratch, \value
    movabsq $0x0f0f0f0f0f0f0f0f, %rcx
    andq    %rcx, \value
    .endm

# Function:     dwordbin2hexascii
# Input:        edi = unsigned dword.
# Output:       rax = eight uppercase digits, units in al.
# Clobbers:     flags only. Saves three registers on the stack.
    .global dwordbin2hexascii
    .type   dwordbin2hexascii, @function
dwordbin2hexascii:
    .cfi_startproc
    .irp    reg, rbx, rcx, rdx
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    movl    %edi, %eax
    spread  %rax, %rdx
    movabsq $0x0606060606060606, %rbx
    shlq    $4, %rcx                    # Reuse the final nibble mask
    addq    %rbx, %rax
    andq    %rax, %rcx
    subq    %rbx, %rax
    shrq    $1, %rcx
    subq    %rcx, %rax
    shrq    $3, %rcx
    subq    %rcx, %rax
    shrq    $1, %rbx
    addq    %rcx, %rbx
    shlq    $4, %rbx
    orq     %rbx, %rax
    .irp    reg, rdx, rcx, rbx
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   dwordbin2hexascii, .-dwordbin2hexascii

# Function:     qwordbin2hexascii
# Input:        rdi = unsigned quadword. Requires SSE4.1 for pinsrq.
# Output:       rdx:rax = sixteen uppercase ASCII digits, units in al.
#               chaos_display selects memory order for stores of rax then rdx.
# Clobbers:     flags only by default. The chaos_volatile demo build also
#               clobbers rcx, r8 and xmm0..2 as allowed by SysV.
    .global qwordbin2hexascii
    .type   qwordbin2hexascii, @function
qwordbin2hexascii:
    .cfi_startproc
    # The chaos_demo GNU-as sibling uses only the SysV save set.
    .ifndef chaos_volatile
    pushq   %rcx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rcx, -16
    pushq   %r8
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r8, -24
    subq    $48, %rsp
    .cfi_adjust_cfa_offset 48
    movdqu  %xmm0, (%rsp)
    movdqu  %xmm1, 16(%rsp)
    movdqu  %xmm2, 32(%rsp)
    .endif

    movl    %edi, %eax
    movq    %rdi, %rdx
    shrq    $32, %rdx
    spread  %rax, %r8
    spread  %rdx, %r8
    movq    %rax, %xmm0
    pinsrq  $1, %rdx, %xmm0
    shlq    $4, %rcx
    movq    %rcx, %xmm1
    pinsrq  $1, %rcx, %xmm1
    movabsq $0x0606060606060606, %rax
    movq    %rax, %xmm2
    pinsrq  $1, %rax, %xmm2

    # Apply the same adjustment to all sixteen unpacked nibbles.
    paddb   %xmm2, %xmm0
    pand    %xmm0, %xmm1
    psubb   %xmm2, %xmm0
    psrlw   $1, %xmm1
    psubb   %xmm1, %xmm0
    psrlw   $3, %xmm1
    psubb   %xmm1, %xmm0
    psrlw   $1, %xmm2
    paddb   %xmm2, %xmm1
    psllw   $4, %xmm1
    paddb   %xmm1, %xmm0
    movq    %xmm0, %rax
    pextrq  $1, %xmm0, %rdx
    .ifdef  chaos_display
    xchgq   %rax, %rdx
    bswapq  %rax
    bswapq  %rdx
    .endif

    .ifndef chaos_volatile
    movdqu  (%rsp), %xmm0
    movdqu  16(%rsp), %xmm1
    movdqu  32(%rsp), %xmm2
    addq    $48, %rsp
    .cfi_adjust_cfa_offset -48
    popq    %r8
    .cfi_restore %r8
    .cfi_adjust_cfa_offset -8
    popq    %rcx
    .cfi_restore %rcx
    .cfi_adjust_cfa_offset -8
    .endif
    ret
    .cfi_endproc
    .size   qwordbin2hexascii, .-qwordbin2hexascii

    .section .note.GNU-stack,"",@progbits
