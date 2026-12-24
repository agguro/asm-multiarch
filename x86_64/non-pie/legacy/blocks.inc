# =============================================================================
# Project:      asm-linux-maintenance
# File:         blocks.inc
# Description:  Direction-specific aligned block loops for Agner Fog's examples.
# Author:       Agner Fog, 2008-07-09, forward revision 2008-08-24
# Architecture: i386 | Linux cdecl | AT&T Syntax
# =============================================================================
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html

# ESI and EDI point at the low edge for forward moves and one past the
# high edge for reverse moves. Load a whole chunk before storing any of it.
    .macro  part bytes
    testl   $\bytes, %edx
    jz      1f
    .ifdef  backward
    subl    $\bytes, %esi
    subl    $\bytes, %edi
    .endif
    .if     \bytes >= 8
    movq    (%esi), %xmm0
    .if     \bytes >= 16
    movq    8(%esi), %xmm1
    .endif
    .if     \bytes == 32
    movq    16(%esi), %xmm2
    movq    24(%esi), %xmm3
    movq    %xmm2, 16(%edi)
    movq    %xmm3, 24(%edi)
    .endif
    .if     \bytes >= 16
    movq    %xmm1, 8(%edi)
    .endif
    movq    %xmm0, (%edi)
    .elseif \bytes == 4
    movl    (%esi), %eax
    movl    %eax, (%edi)
    .elseif \bytes == 2
    movw    (%esi), %ax
    movw    %ax, (%edi)
    .else
    movb    (%esi), %al
    movb    %al, (%edi)
    .endif
    .ifndef backward
    addl    $\bytes, %esi
    addl    $\bytes, %edi
    .endif
1:
    .endm
    .macro  residual
    part    8
    part    4
    part    2
    part    1
    .endm

    .ifdef  backward
    addl    %ecx, %esi
    addl    %ecx, %edi
    .endif
    movl    %ecx, %edx
    cmpl    $64, %ecx
    jb      .Lsmall
    movl    %edi, %edx
    .ifndef backward
    negl    %edx
    .endif
    andl    $15, %edx
    subl    %edx, %ecx
    residual

# The aligned source block containing the first byte can start before
# the requested range. All such loads stay within pages touched by it.
    movl    %esi, %eax
    andl    $15, %eax
    subl    %eax, %esi
    movl    %ecx, %edx
    andl    $31, %edx
    andl    $-32, %ecx
    cmpl    _CacheBypassLimit, %ecx
    ja      .Lstream
    jmp     *.Ldispatch(,%eax,4)
.Lstream:
    jmp     *.Lnt(,%eax,4)

# Join adjacent aligned vectors at a constant byte offset. The SSE2
# multiples of four retain MOVSS/MOVSD and lane permutations. The generic
# case merges a right-shifted low block with a left-shifted high block.
    .macro  join low, high, out, u, mode
    .ifc    \mode,align
    movdqa  \high, \out
    palignr $\u, \low, \out
    .else
    .ifc    \mode,vex
    vpalignr $\u, \low, \high, \out
    .else
    .ifc    \mode,mask
    movdqa  \low, \out
    pshufb  %xmm4, \out
    movdqa  \high, %xmm3
    pshufb  %xmm5, %xmm3
    por     %xmm3, \out
    .else
    .if     \u == 4
    movaps  \low, \out
    movss   \high, \out
    pshufd  $0x39, \out, \out
    .elseif \u == 8
    movaps  \low, \out
    movsd   \high, \out
    shufps  $0x4e, \out, \out
    .elseif \u == 12
    pshufd  $0x93, \high, \out
    pshufd  $0x93, \low, %xmm3
    movss   %xmm3, \out
    .else
    movdqa  \low, \out
    movdqa  \high, %xmm3
    psrldq  $\u, \out
    pslldq  $16-\u, %xmm3
    por     %xmm3, \out
    .endif
    .endif
    .endif
    .endif
    .endm

# Carry the next aligned block in xmm0. In reverse order the aligned
# high block must be loaded before the store that could overwrite it.
    .macro  block u, mode, store
    .ifdef  backward
    subl    $16, %esi
    subl    $16, %edi
    .endif
    .if     \u == 0
    movaps  (%esi), %xmm2
    .else
    .ifdef  backward
    movdqa  (%esi), %xmm1
    join    %xmm1, %xmm0, %xmm2, \u, \mode
    .else
    movdqa  16(%esi), %xmm1
    join    %xmm0, %xmm1, %xmm2, \u, \mode
    .endif
    movdqa  %xmm1, %xmm0
    .endif
    \store  %xmm2, (%edi)
    .ifndef backward
    addl    $16, %esi
    addl    $16, %edi
    .endif
    .endm

    .macro  kernel u, mode, store
    .ifc    \mode,mask
    movdqu  .Lmasks+16(%eax), %xmm4
    movdqu  .Lmasks(%eax), %xmm5
    .endif
    .if     \u != 0
    movdqa  (%esi), %xmm0
    .endif
2:
    block   \u, \mode, \store
    block   \u, \mode, \store
    subl    $32, %ecx
    jne     2b
    testl   $16, %edx
    jz      3f
    block   \u, \mode, \store
3:
    .ifnc   \store,movdqa
    sfence
    .endif
    .ifc    \mode,vex
    vzeroupper
    .endif
    addl    %eax, %esi
    jmp     .Ltail
    .endm
.Laligned:
    kernel  0, plain, movdqa
.Lbypass:
    kernel  0, plain, movntps
    .irp    u,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    .set    .Lsse\u, .
    kernel  \u, plain, movdqa
    .set    .Lstream\u, .
    kernel  \u, plain, movntdq
    .set    .Lalign\u, .
    kernel  \u, align, movdqa
    .ifdef  avx
    .set    .Lvex\u, .
    kernel  \u, vex, movdqa
    .endif
    .endr
    .ifdef  shuffle
.Lshuffle:
    kernel  1, mask, movdqa
    .endif

.Lsmall:
    part    32
    part    16
.Ltail:
    residual
    popl    %edi
    popl    %esi
    movl    4(%esp), %eax
    ret

# First cached call copies the selected 16-entry table. SSE2 is the floor.
.Lchoose:
    pushal
    movl    $.Lsse_table, %esi
    .ifdef  auto
    movl    $1, %eax
    cpuid
    btl     $9, %ecx
    jnc     .Linstall
    movl    $.Lalign_table, %esi
    .endif
    .ifdef  ssse3
    movl    $.Lalign_table, %esi
    .endif
    .ifdef  shuffle
    movl    $.Lshuffle_table, %esi
    .endif
    .ifdef  avx
    movl    $.Lvex_table, %esi
    .endif
.Linstall:
    movl    $.Ldispatch, %edi
    movl    $16, %ecx
    rep movsl
    popal
    jmp     *.Ldispatch(,%eax,4)

    .pushsection .data
    .balign 16
.Ldispatch:
    .rept   16
    .long   .Lchoose
    .endr
    .popsection
    .pushsection .rodata
    .balign 16
.Lsse_table:
    .long   .Laligned
    .irp    u,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    .long   .Lsse\u
    .endr
.Lalign_table:
    .long   .Laligned
    .irp    u,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    .long   .Lalign\u
    .endr
.Lnt:
    .long   .Lbypass
    .irp    u,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    .long   .Lstream\u
    .endr
    .ifdef  avx
.Lvex_table:
    .long   .Laligned
    .irp    u,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    .long   .Lvex\u
    .endr
    .endif
    .ifdef  shuffle
.Lshuffle_table:
    .long   .Laligned
    .rept   15
    .long   .Lshuffle
    .endr
.Lmasks:
    .fill   16, 1, 255
    .byte   0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
    .fill   16, 1, 255
    .endif
    .popsection
