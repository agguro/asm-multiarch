# =============================================================================
# Project:      asm-linux-maintenance
# File:         ascii_case.inc
# Description:
#   Shared body for the three in-place ASCII case operations. Each caller
#   sets WIDTH and FILTER. Aligned loads never cross a page. A block with a
#   terminator is handled bytewise, so no bytes after NUL are overwritten.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    CASE_BIT, 32
    .equ    UPPER, 1
    .equ    LOWER, 2
    .equ    TOGGLE, 3

    .if     FILTER == UPPER
    .equ    FIRST, 'a'
    .else
    .equ    FIRST, 'A'
    .endif

    .section .rodata
    .balign WIDTH
.Lbelow:
    .fill   WIDTH, 1, FIRST-1
.Labove:
    .fill   WIDTH, 1, FIRST+26
.Lcase_bit:
    .fill   WIDTH, 1, CASE_BIT

    .section .text
    movq    %rdi, %rax
    jmp     .Lalign

    # Peel to a naturally aligned load; reuse this code for the final
    # partial block. Unsigned subtraction rejects bytes below FIRST too.
.Lbyte:
    movzbl  (%rdi), %edx
    testb   %dl, %dl
    jz      .Ldone
    .if     FILTER == TOGGLE
    andb    $0xdf, %dl              # Fold either ASCII range onto A..Z
    .endif
    subb    $FIRST, %dl
    cmpb    $25, %dl
    ja      .Lskip
    xorb    $CASE_BIT, (%rdi)
.Lskip:
    incq    %rdi
.Lalign:
    testq   $WIDTH-1, %rdi
    jnz     .Lbyte

.Lblock:
    # For toggle, fold a copy of the input; never fold the stored
    # nonletters. Signed comparisons exclude all high-bit input bytes.
    .if     WIDTH == 16
    movdqa  (%rdi), %xmm0
    pxor    %xmm1, %xmm1
    pcmpeqb %xmm0, %xmm1
    pmovmskb %xmm1, %edx
    testl   %edx, %edx
    jnz     .Lbyte
    movdqa  %xmm0, %xmm1
    .if     FILTER == TOGGLE
    movdqa  .Lcase_bit(%rip), %xmm1
    pandn   %xmm0, %xmm1
    .endif
    movdqa  .Labove(%rip), %xmm2
    pcmpgtb %xmm1, %xmm2
    pcmpgtb .Lbelow(%rip), %xmm1
    pand    %xmm2, %xmm1
    pand    .Lcase_bit(%rip), %xmm1
    pxor    %xmm1, %xmm0
    movdqa  %xmm0, (%rdi)
    .elseif WIDTH == 32
    vmovdqa (%rdi), %ymm0
    vpxor   %ymm1, %ymm1, %ymm1
    vpcmpeqb %ymm0, %ymm1, %ymm1
    vpmovmskb %ymm1, %edx
    testl   %edx, %edx
    jnz     .Lbyte
    .if     FILTER == TOGGLE
    vmovdqa .Lcase_bit(%rip), %ymm1
    vpandn  %ymm0, %ymm1, %ymm1
    .else
    vmovdqa %ymm0, %ymm1
    .endif
    vmovdqa .Labove(%rip), %ymm2
    vpcmpgtb %ymm1, %ymm2, %ymm2
    vpcmpgtb .Lbelow(%rip), %ymm1, %ymm1
    vpand   %ymm2, %ymm1, %ymm1
    vpand   .Lcase_bit(%rip), %ymm1, %ymm1
    vpxor   %ymm1, %ymm0, %ymm0
    vmovdqa %ymm0, (%rdi)
    .elseif WIDTH == 64
    vmovdqa64 (%rdi), %zmm0
    vpxord  %zmm1, %zmm1, %zmm1
    vpcmpeqb %zmm0, %zmm1, %k1
    kortestq %k1, %k1               # All 64 lane bits matter, not just 16
    jnz     .Lbyte
    vmovdqa64 .Lcase_bit(%rip), %zmm2
    .if     FILTER == TOGGLE
    vpandnd %zmm0, %zmm2, %zmm1
    .else
    vmovdqa64 %zmm0, %zmm1
    .endif
    vpcmpgtb .Lbelow(%rip), %zmm1, %k1
    vpcmpltb .Labove(%rip), %zmm1, %k2
    kandq   %k2, %k1, %k1
    # Per-byte masked addition/subtraction avoids a dword-granularity XOR.
    .if     FILTER == UPPER
    vpsubb  %zmm2, %zmm0, %zmm0{%k1}
    .elseif FILTER == LOWER
    vpaddb  %zmm2, %zmm0, %zmm0{%k1}
    .else
    vpxord  %zmm2, %zmm0, %zmm1
    vmovdqu8 %zmm1, %zmm0{%k1}
    .endif
    vmovdqa64 %zmm0, (%rdi)
    .else
    .error  "unsupported vector width"
    .endif
    addq    $WIDTH, %rdi
    jmp     .Lblock

.Ldone:
    .if     WIDTH > 16
    vzeroupper
    .endif
    ret
