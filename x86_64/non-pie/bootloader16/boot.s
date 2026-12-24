# =============================================================================
# Project:      asm-linux-maintenance
# File:         boot.s
# Description:  Find KERNEL.BIN in a 1.44 MiB FAT12 root and follow its chain.
# Architecture: x86 BIOS | 16-bit real mode | AT&T Syntax
# =============================================================================
# The Mike Operating System bootloader, based on a free loader by E Dehling.
# Copyright (C) 2006 - 2013 MikeOS Developers -- see doc/LICENSE.TXT

    .code16
    .section .text
    .global _start
_start:
    jmp     begin
    nop
    .ascii  "BOOTDISK"
    .short  512                         # Sector size
    .byte   1                           # One sector per cluster
    .short  1                           # Reserved boot sector
    .byte   2                           # FAT copies
    .short  224, 2880                   # Root entries and total sectors
    .byte   0xf0
    .short  9                           # Sectors per FAT
track:
    .short  18
heads:
    .short  2
    .long   0, 0
    .short  0
    .byte   41
    .long   0
    .ascii  "BOOTDISK   FAT12   "

begin:
    cli
    movw    $0x09e0, %ax                # Stack follows the sector and scratch area.
    movw    %ax, %ss
    movw    $4096, %sp
    sti
    cld
    movw    $0x07c0, %ax
    movw    %ax, %ds
    movb    %dl, drive
    testb   %dl, %dl
    jz      .Lroot
    movb    $8, %ah                     # Query geometry for a nonzero BIOS drive.
    int     $0x13
    jc      .Ldisk_error
    andw    $63, %cx
    movw    %cx, track
    movzbw  %dh, %ax
    incw    %ax
    movw    %ax, heads
.Lroot:
    pushw   %ds
    popw    %es
    movw    $19, %ax                    # Boot sector plus two nine-sector FATs
    movw    $buffer, %bx
    movw    $14, %bp
    call    read_sectors
    movw    $buffer, %di
    movw    $224, %dx
.Lentry:
    pushw   %di
    movw    $filename, %si
    movw    $11, %cx
    repe cmpsb
    popw    %di
    je      .Lfound
    addw    $32, %di
    decw    %dx
    jnz     .Lentry
    movw    $missing, %si
    jmp     .Lreport
.Lfound:
    movw    26(%di), %ax
    movw    %ax, cluster
    movw    $1, %ax
    movw    $9, %bp
    call    read_sectors
    movw    $0x2000, %ax
    movw    %ax, %es
    xorw    %bx, %bx
.Lload:
    movw    cluster, %ax
    cmpw    $2, %ax
    jb      .Ldisk_error
    cmpw    $2848, %ax                  # Last sector 2879 corresponds to cluster 2848.
    ja      .Ldisk_error
    addw    $31, %ax
    movw    $1, %bp
    call    read_sectors

# FAT12 packs adjacent entries into three bytes. Odd entries start four
# bits into their word, even entries use the low twelve bits.
    movw    cluster, %si
    movw    %si, %ax
    shrw    $1, %si
    addw    %ax, %si
    movw    buffer(%si), %dx
    testb   $1, %al
    jz      .Leven
    shrw    $4, %dx
.Leven:
    andw    $0xfff, %dx
    cmpw    $0xff8, %dx
    jae     .Llaunch
    movw    %dx, cluster
    addw    $512, %bx
    jnc     .Lload                      # Reject chains beyond one 64 KiB segment.
.Ldisk_error:
    movw    $disk_error, %si
.Lreport:
    xorw    %bx, %bx
.Lprint:
    lodsb
    testb   %al, %al
    jz      .Lreboot
    movb    $14, %ah
    int     $0x10
    jmp     .Lprint
.Lreboot:
    xorw    %ax, %ax
    int     $0x16
    int     $0x19
    hlt
.Llaunch:
    movb    drive, %dl
    ljmp    $0x2000, $0

# Function:     read_sectors
# Input:        ax = start LBA, bp = count on this track, es:bx = buffer.
# Output:       Read data or report failure after three attempts.
# Clobbers:     Flags. BIOS disk reset is attempted after a failed read.
    .type   read_sectors, @function
read_sectors:
    pusha
    xorw    %dx, %dx
    divw    track
    movb    %dl, %cl
    incb    %cl                         # CHS sectors are one-based.
    xorw    %dx, %dx
    divw    heads
    movb    %dl, %dh
    movb    %al, %ch
    movb    drive, %dl
    movw    %bp, %ax
    movb    $2, %ah
    movw    $3, %si
.Lretry:
    pusha
    stc
    int     $0x13
    popa
    jnc     .Lok
    pusha
    xorw    %ax, %ax
    int     $0x13
    popa
    decw    %si
    jnz     .Lretry
    jmp     .Ldisk_error
.Lok:
    popa
    ret
    .size   read_sectors, .-read_sectors

filename:
    .ascii  "KERNEL  BIN"
disk_error:
    .asciz  "Floppy error! Press any key..."
missing:
    .asciz  "KERNEL.BIN not found!"
drive:
    .byte   0
cluster:
    .short  0
    .org    510
    .short  0xaa55
buffer:
    .section .note.GNU-stack,"",@progbits
