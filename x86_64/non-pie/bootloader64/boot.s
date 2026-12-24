# =============================================================================
# Project:      asm-linux-maintenance
# File:         boot.s
# Description:  Enter long mode directly from a real-mode BIOS sector.
# Architecture: x86 BIOS | i386 to x86-64 | AT&T Syntax
# Source:       http://wiki.osdev.org/Entering_Long_Mode_Directly
# Credits:      Original OSDev contributor, Agguro's build and commentary.
# =============================================================================

    .equ    tables, 0x9000
    .equ    writable_present, 3
    .code16
    .section .text
    .global _start
_start:
    ljmp    $0, $real                   # Accept either BIOS CS:IP convention.
real:
    cli
    xorw    %ax, %ax
    movw    %ax, %ss
    movw    $_start, %sp
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %fs
    movw    %ax, %gs
    cld
    call    cpu_check
    jc      unsupported
    movl    $tables, %edi
    jmp     map_pages
unsupported:
    movw    $error, %si
    pushal
.Lprint:
    lodsb
    testb   %al, %al
    jz      .Ldone
    movb    $14, %ah
    xorw    %bx, %bx
    int     $0x10
    jmp     .Lprint
.Ldone:
    popal
.Lstop:
    hlt
    jmp     .Lstop

    .balign 4
idt:
    .short  0
    .long   0

# ES:DI points to four page-aligned frames. Clearing all four first
# also clears the upper dword of every 64-bit entry.
map_pages:
    pushw   %di
    movw    $4096, %cx
    xorl    %eax, %eax
    rep stosl
    popw    %di
    .irp    offset, 0, 4096, 8192
    leal    4096+\offset(%di), %eax
    orl     $writable_present, %eax
    movl    %eax, \offset(%di)
    .endr
    pushw   %di
    addw    $12288, %di
    movl    $writable_present, %eax
.Lpage:
    movl    %eax, (%di)
    addl    $4096, %eax
    addw    $8, %di
    cmpl    $0x200000, %eax
    jb      .Lpage
    popw    %di

transition:
    movb    $0xff, %al                  # Mask both programmable interrupt controllers.
    outb    %al, $0xa1
    outb    %al, $0x21
    nop
    nop
    lidt    idt                         # No handlers during the switch.
    movl    $0xa0, %eax                 # CR4.PAE and CR4.PGE
    movl    %eax, %cr4
    movl    %edi, %cr3
    movl    $0xc0000080, %ecx
    rdmsr
    orl     $0x100, %eax                # EFER.LME
    wrmsr
    movl    %cr0, %ebx
    orl     $0x80000001, %ebx           # PG and PE together
    movl    %ebx, %cr0
    lgdt    descriptor
    ljmp    $8, $long_mode

    .balign 8
gdt:
    .quad   0, 0x0020980000000000, 0x0000920000000000
descriptor:
    .short  .-gdt-1
    .long   gdt

    .code64
long_mode:
    movw    $16, %ax
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %fs
    movw    %ax, %gs
    movl    $0xb8000, %edi
    .include "screen.inc"
.Lhalt:
    hlt
    jmp     .Lhalt

    .code16
error:
    .asciz  "ERROR: CPU does not support long mode."

# Function:     cpu_check
# Output:       CF set if ID cannot change or extended CPUID lacks LM.
# Clobbers:     eax, ebx, ecx, edx, flags. Restore the original ID bit.
    .type   cpu_check, @function
cpu_check:
    pushfl
    popl    %eax
    movl    %eax, %ecx
    xorl    $1<<21, %eax
    pushl   %eax
    popfl
    pushfl
    popl    %eax
    xorl    %ecx, %eax
    pushl   %ecx
    popfl
    testl   $1<<21, %eax
    jz      .Lfail
    movl    $0x80000000, %eax
    cpuid
    cmpl    $0x80000001, %eax
    jb      .Lfail
    movl    $0x80000001, %eax
    cpuid
    testl   $1<<29, %edx
    jz      .Lfail
    ret                                 # TEST also clears carry.
.Lfail:
    stc
    ret
    .size   cpu_check, .-cpu_check
    .org    510
    .short  0xaa55
    .section .note.GNU-stack,"",@progbits
