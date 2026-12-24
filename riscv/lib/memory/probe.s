# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Compare complete guarded windows with a bytewise snapshot.
# Architecture: RISC-V 64 | RV64GC little-endian Linux process entry
# =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    WINDOW, 512
    .equ    AT_HWCAP, 16
    .equ    HWCAP_V, 1 << 21

    .section .bss
    .balign REGION
snapshot:
    .skip   WINDOW
reference:
    .skip   WINDOW
    .balign REGION
    .skip   REGION-WINDOW
actual:
    .skip   WINDOW
guard:
    .skip   REGION

    .section .text
    .p2align 2

# Run all entries against both threshold settings. Use s1-s3 as
# window bases, s4-s6 as offsets and count, s7 as the function.
# Read auxv before V use. Exit 77 if unavailable, 1 on mismatch,
# 2 if the inaccessible region could not be established, else zero.
    .global _start
    .type   _start, @function
_start:
    ld      a1, 0(sp)
    addi    a2, sp, 16
    addi    s0, a1, -1
    beqz    s0, .Lprotect
    slli    a1, a1, 3
    add     a2, a2, a1
.Lenv:
    ld      a3, 0(a2)
    addi    a2, a2, 8
    bnez    a3, .Lenv
.Laux:
    ld      a3, 0(a2)
    ld      a4, 8(a2)
    addi    a2, a2, 16
    beqz    a3, .Lunsupported
    li      t6, AT_HWCAP
    bne     a3, t6, .Laux
    li      t5, HWCAP_V
    and     t5, a4, t5
    beq     t5, zero, .Lunsupported
.Lprotect:
    lla     a0, guard
    li      a1, REGION
    li      a2, 0
    li      a7, SYS_MPROTECT
    ecall
    bnez    a0, .Lerror
    lla     s1, snapshot
    lla     s2, reference
    lla     s3, actual
    mv      s11, sp
    li      a1, 0
    li      a2, 19
.Lpattern:
    slliw   t0, a2, 4
    addw    a2, a2, t0
    addi    a2, a2, 13
    srliw   t0, a2, 11
    xor     a3, a2, t0
    add     t0, s1, a1
    sb      a3, 0(t0)
    addi    a1, a1, 1
    li      t6, WINDOW
    bltu    a1, t6, .Lpattern
    li      s8, 4194304
.Lpolicy:
    lla     a0, _CacheBypassLimit
    sd      s8, 0(a0)
    .macro  copies fn
    lla     s7, \fn
    li      s9, 0
    call    .Lsweep
    li      s9, 1
    call    .Lsweep
    .endm
    .macro  moves fn
    lla     s7, \fn
    li      s9, 2
    call    .Lsweep
    li      s9, 3
    call    .Lsweep
    li      s9, 4
    call    .Lsweep
    .endm
    .macro  fills fn
    lla     s7, \fn
    li      s9, 5
    call    .Lsweep
    .endm
    bnez    s0, .Lvectors
    copies  _memcpy
    moves   _memmove
    fills   _memset
    j       .Lfinish
.Lvectors:
    copies  memcpy_slide
    copies  memcpy_gather
    copies  memcpy_merge
    moves   memmove_slide
    moves   memmove_gather
    moves   memmove_merge
    fills   memset_vector
    fills   memset_stream
.Lfinish:
    beqz    s8, .Lsuccess
    li      s8, 0
    j       .Lpolicy
.Lsuccess:
    li      a0, 0
    j       .Lexit
.Lunsupported:
    li      a0, 77
    j       .Lexit
.Lerror:
    li      a0, 2
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall

# Private loop. s9 selects the source or destination beside the guard.
# The callee must preserve s1-s11 including s10 holding the return PC.
.Lsweep:
    mv      s10, ra
    li      s6, 0
.Llength:
    li      s4, 1
.Ldest:
    li      s5, 1
.Lsource:
    li      a0, 0
.Lreset:
    add     t0, s1, a0
    ld      a1, 0(t0)
    add     t0, s2, a0
    sd      a1, 0(t0)
    add     t0, s3, a0
    sd      a1, 0(t0)
    addi    a0, a0, 8
    li      t6, WINDOW
    bltu    a0, t6, .Lreset
    addi    a4, s4, 304
    addi    a5, s5, 304
    beqz    s9, .Lnear_source
    mv      a4, s4
    j       .Lmode
.Lnear_source:
    mv      a5, s5
.Lmode:
# Mode 2 covers equality and short distances. Modes 3 and 4
# separate starts by 49..79 bytes to exercise longer overlaps.
    li      t6, 2
    bltu    s9, t6, .Laddresses
    addi    a4, s4, 304
    li      t6, 3
    bne     s9, t6, .Lother
    addi    a5, a5, -64
.Lother:
    li      t6, 4
    bne     s9, t6, .Laddresses
    addi    a4, a4, -64
.Laddresses:
    add     a0, s3, a4
    add     a1, s3, a5
    add     a6, s2, a4
    add     a7, s1, a5
    li      a2, 0
    li      t6, 5
    bne     s9, t6, .Lcopy
    li      a1, 0xff11
    mul     a1, a1, s5              # Include high bits outside the byte.
    beqz    s6, .Lcall
.Lfill:
    add     t0, a6, a2
    sb      a1, 0(t0)
    addi    a2, a2, 1
    bltu    a2, s6, .Lfill
    j       .Lcall
.Lcopy:
    beqz    s6, .Lcall
.Lbyte:
    add     t0, a7, a2
    lbu     t1, 0(t0)
    add     t0, a6, a2
    sb      t1, 0(t0)
    addi    a2, a2, 1
    bltu    a2, s6, .Lbyte
.Lcall:
    addi    sp, sp, -16
    sd      a0, 0(sp)
    jalr    s7
    ld      a3, 0(sp)
    addi    sp, sp, 16
    bne     a0, a3, .Lfail
    bne     sp, s11, .Lfail
    li      a0, 0
.Lcompare:
    add     t0, s2, a0
    ld      a1, 0(t0)
    add     t0, s3, a0
    ld      a2, 0(t0)
    bne     a1, a2, .Lfail
    addi    a0, a0, 8
    li      t6, WINDOW
    bltu    a0, t6, .Lcompare
    addi    s5, s5, 1
    li      t6, 16
    bleu    s5, t6, .Lsource
    addi    s4, s4, 1
    li      t6, 16
    bleu    s4, t6, .Ldest
    addi    s6, s6, 1
    li      t6, 192
    bleu    s6, t6, .Llength
    jr      s10
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
