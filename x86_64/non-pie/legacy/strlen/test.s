# =============================================================================
# Project:      asm-linux-maintenance
# File:         test.s
# Description:
#   Static ELF32 test process. Sweep all block offsets with zeros preceding
#   the string and put the terminator just before an inaccessible page.
# Architecture: i386 | Linux process entry and cdecl | AT&T Syntax
# =============================================================================

    .equ    PAGE, 4096
    .equ    SYS_MPROTECT, 125
    .equ    SYS_EXIT, 1
    .section .bss
    .balign PAGE
.Lbuffer:
    .zero   PAGE
.Lguard:
    .zero   PAGE

    .section .text
# Function:     _start
#   No input. Exit 0 on success, 1 on value or preservation error, 2 if
#   guard setup failed. EDI locates the terminator, ESI counts down.
    .global _start
    .type   _start, @function
_start:
    movl    $SYS_MPROTECT, %eax
    movl    $.Lguard, %ebx
    movl    $PAGE, %ecx
    xorl    %edx, %edx
    int     $0x80
    movl    $2, %ebx
    testl   %eax, %eax
    jnz     .Lexit
    movl    %esp, %ebp
    movl    $.Lguard-1, %edi
    movl    $257, %esi

    # Fill just the longest string. Shorter cases exclude one more byte
    # per iteration by setting its predecessor to zero.
.Lfill:
    movb    $0xff, -1(%edi)
    decl    %edi
    decl    %esi
    jnz     .Lfill
    movl    $.Lguard-1, %edi
    movl    $257, %esi
.Lcase:
    movl    %edi, %eax
    subl    %esi, %eax
    movb    $0, -1(%eax)
    subl    $12, %esp               # With the argument, pad to 16 bytes
    pushl   %eax
    call    strlen
    addl    $16, %esp
    cmpl    %esi, %eax
    jne     .Lfail
    cmpl    %esp, %ebp
    jne     .Lfail
    cmpl    $2, %ebx
    jne     .Lfail
    cmpl    $.Lguard-1, %edi
    jne     .Lfail
    decl    %esi
    jns     .Lcase
    xorl    %ebx, %ebx
    jmp     .Lexit
.Lfail:
    movl    $1, %ebx
.Lexit:
    movl    $SYS_EXIT, %eax
    int     $0x80
    .size   _start, .-_start
    .section .note.GNU-stack, "", @progbits
