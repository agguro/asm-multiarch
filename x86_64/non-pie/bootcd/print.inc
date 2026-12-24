# =============================================================================
# Project:      asm-linux-maintenance
# File:         print.inc
# Description:  Output a BIOS teletype string.
# Architecture: i386 BIOS | AT&T Syntax
# =============================================================================

# BIOS teletype, DS:SI points to a zero-terminated string, BX selects
# page and color. Preserve the integer registers.
    .type   print, @function
print:
    pusha
.Lchar:
    lodsb
    testb   %al, %al
    jz      .Ldone
    movb    $14, %ah
    int     $0x10
    jmp     .Lchar
.Ldone:
    popa
    ret
    .size   print, .-print
