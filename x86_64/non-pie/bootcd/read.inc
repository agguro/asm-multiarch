# =============================================================================
# Project:      asm-linux-maintenance
# File:         read.inc
# Description:  Bounded BIOS reads from a single ISO root block.
# Architecture: i386 BIOS | AT&T Syntax
# =============================================================================

# Function:     load_file
# Input:        DS addresses drive, name and a 16-byte disk address packet.
# Output:       CF clear for a loaded file at destination:0, set on error.
# Clobbers:     AX, BX, CX, DX, SI, DI, ES, flags.
# Read sector 16, then the first root block. ISO directory records store
# both byte orders. Their little-endian extent and length start at 2 and 10.
    .type   load_file, @function
load_file:
    movw    $destination, %ax
    movw    %ax, %es
    movl    $16, %eax
    call    read_one
    jc      .Lbad
    cmpl    $0x30444301, %es:0
    jne     .Lbad
    cmpw    $0x3130, %es:4
    jne     .Lbad
    movl    %es:158, %eax
    call    read_one
    jc      .Lbad
    xorw    %di, %di
.Lentry:
    cmpw    $2048-34, %di
    ja      .Lbad
    movzbw  %es:(%di), %bx
    cmpw    $34, %bx
    jb      .Lbad
    addw    %di, %bx
    cmpw    $2048, %bx
    ja      .Lbad
    cmpb    $33+name_end-name+2, %es:(%di)
    jb      .Lnext
    cmpb    $name_end-name+2, %es:32(%di)
    jne     .Lnext
    testb   $0x82, %es:25(%di)          # Skip directories and split extents.
    jnz     .Lnext
    movw    $name, %si
    movw    $name_end-name, %cx
    pushw   %di
    addw    $33, %di
    repe cmpsb
    popw    %di
    jne     .Lnext
    cmpw    $0x313b, %es:33+name_end-name(%di)
    je      .Lfound
.Lnext:
    movw    %bx, %di
    jmp     .Lentry
.Lbad:
    stc
    ret
.Lfound:
    movl    %es:10(%di), %eax
    decl    %eax                        # ceil(size / 2048), reject zero too
    cmpl    $capacity*2048, %eax
    jae     .Lbad
    shrl    $11, %eax
    incw    %ax
    movw    %ax, packet+2
    movl    %es:2(%di), %eax
    jmp     read_blocks
read_one:
    movw    $1, packet+2
read_blocks:
    movl    %eax, packet+8
    movb    drive, %dl
    movb    $0x42, %ah
    movw    $packet, %si
    int     $0x13
    ret
    .size   load_file, .-load_file
drive:
    .byte   0
    .balign 4
packet:
    .short  16, 1, 0, destination
    .quad   16
