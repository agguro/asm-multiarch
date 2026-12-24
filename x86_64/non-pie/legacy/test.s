# =============================================================================
# Project:      asm-linux-maintenance
# File:         test.s
# Description:  Compare legacy memory routines with a snapshot byte reference.
# Architecture: i386 | Linux process entry and cdecl | AT&T Syntax
# =============================================================================

    .section .bss
    .balign 4096
before:
    .skip   4096
arena:
    .skip   4096
after:
    .skip   4096
snapshot:
    .skip   4096
expected:
    .skip   4096
src:
    .skip   4
dst:
    .skip   4
count:
    .skip   4
offset:
    .skip   4
policy:
    .skip   4

    .section .text
    .global _start
    .type   _start, @function
_start:
    .irp    page,before,after
    movl    $125, %eax                  # mprotect(PROT_NONE)
    movl    $\page, %ebx
    movl    $4096, %ecx
    xorl    %edx, %edx
    int     $0x80
    testl   %eax, %eax
    jne     .Lfail
    .endr
    movl    $snapshot, %edi
    movl    $4096, %ecx
    movl    $123, %eax
.Lseed:
    imull   $1664525, %eax, %eax
    addl    $1013904223, %eax
    movl    %eax, %edx
    shrl    $24, %edx
    movb    %dl, (%edi)
    incl    %edi
    loop    .Lseed
    movl    %esp, %ebp
.Lpolicy:
    movl    $0, count
.Llength:
    movl    $0, offset
.Lposition:
    movl    offset, %eax
    movl    %eax, %edx
    andl    $15, %eax
    shrl    $4, %edx
    .ifdef  move
    addl    $256, %edx
    addl    $257, %eax
    .else
    addl    $32, %edx
    addl    $320, %eax
    .endif
    .ifdef  fill
    subl    $32, %edx
    imull   $0x11111111, %edx, %edx    # Exercise high bits and all-ones input.
    .endif
    movl    %edx, src
    movl    %eax, dst
    call    verify
    .ifdef  move
    xchgl   %eax, src
    movl    %eax, dst
    call    verify
    .endif
    incl    offset
    cmpl    $256, offset
    jb      .Lposition

# Exercise both guard edges, including zero bytes at a protected address.
    movl    $4096, %eax
    subl    count, %eax
    movl    %eax, src
    movl    $0, dst
    call    verify
    movl    src, %eax
    movl    %eax, dst
    movl    $0, src
    call    verify
    incl    count
    cmpl    $193, count
    jb      .Llength
    movl    $0, _CacheBypassLimit
    incl    policy
    cmpl    $2, policy
    jb      .Lpolicy
    xorl    %ebx, %ebx
    jmp     .Lexit
.Lfail:
    movl    $1, %ebx
.Lexit:
    movl    $1, %eax
    int     $0x80
    .size   _start, .-_start

# Function:     verify
# Input:        src, dst and count are offsets and size in the guarded arena.
# Output:       eax = destination offset. Exit 1 for any discrepancy.
# Clobbers:     eax, ebx, ecx, edx, esi, edi, flags.
    .type   verify, @function
verify:
    movl    $snapshot, %esi
    movl    $arena, %edi
    movl    $1024, %ecx
    rep movsl
    movl    $snapshot, %esi
    movl    $expected, %edi
    movl    $1024, %ecx
    rep movsl
    movl    dst, %edi
    addl    $expected, %edi
    movl    count, %ecx
    .ifdef  fill
    movl    src, %eax
    rep stosb
    .else
    movl    src, %esi
    addl    $snapshot, %esi
    rep movsb
    .endif

    movl    src, %esi
    .ifndef fill
    addl    $arena, %esi
    .endif
    movl    dst, %edi
    addl    $arena, %edi
    movl    $12345, %ebx
    pushl   count
    pushl   %esi
    pushl   %edi
    .ifdef  copy
    call    _memcpy
    .endif
    .ifdef  move
    call    _memmove
    .endif
    .ifdef  fill
    call    _memset
    .endif
    cmpl    (%esp), %eax
    jne     .Lfail
    cmpl    %eax, %edi
    jne     .Lfail
    cmpl    4(%esp), %esi
    jne     .Lfail
    cmpl    $12345, %ebx
    jne     .Lfail
    leal    16(%esp), %eax
    cmpl    %ebp, %eax
    jne     .Lfail
    addl    $12, %esp
    pushfl
    popl    %eax
    testl   $1024, %eax
    jne     .Lfail
    movl    $arena, %esi
    movl    $expected, %edi
    movl    $4096, %ecx
    repe cmpsb
    jne     .Lfail
    movl    dst, %eax
    ret
    .size   verify, .-verify
    .section .note.GNU-stack,"",@progbits
