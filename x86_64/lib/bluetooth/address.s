# =============================================================================
# Project:      asm-linux-maintenance
# File:         address.s
# Description:  Convert Bluetooth addresses between display and socket order.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
digits:
    .ascii  "0123456789ABCDEF"

    .section .text
# Function:     parse_bdaddr
# Input:        rdi = six writable bytes, rsi = NUL-terminated XX:XX:XX:XX:XX:XX.
# Output:       eax = 0 or -1. On error some destination bytes may be written.
# Clobbers:     rax, rcx, rdx, rsi, flags.
    .global parse_bdaddr
    .type   parse_bdaddr, @function
parse_bdaddr:
    subq    $8, %rsp
    movl    $5, %ecx
.Lpair:
    call    nibble
    jc      .Lbad
    shlb    $4, %al
    movb    %al, %dl
    call    nibble
    jc      .Lbad
    orb     %al, %dl
    movb    %dl, (%rdi,%rcx)
    decl    %ecx
    js      .Lend
    lodsb
    cmpb    $58, %al
    je      .Lpair
.Lbad:
    movl    $-1, %eax
    jmp     .Lreturn
.Lend:
    cmpb    $0, (%rsi)
    jne     .Lbad
    xorl    %eax, %eax
.Lreturn:
    addq    $8, %rsp
    ret
    .size   parse_bdaddr, .-parse_bdaddr

# Function:     nibble
# Input:        rsi = next ASCII character.
# Output:       Advance rsi and return al = 0..15 or set CF on error.
# Clobbers:     al, rsi, flags.
    .type   nibble, @function
nibble:
    lodsb
    subb    $48, %al
    cmpb    $9, %al
    jbe     .Lok
    orb     $32, %al
    subb    $49, %al                    # Fold A..F and a..f after subtracting '0'.
    cmpb    $5, %al
    ja      .Linvalid
    addb    $10, %al
.Lok:
    clc
    ret
.Linvalid:
    stc
    ret
    .size   nibble, .-nibble

# Function:     format_bdaddr
# Input:        rdi = 18 writable bytes, rsi = six bytes in socket order.
# Output:       Uppercase colon-separated string including a trailing NUL.
# Clobbers:     rax, rcx, rdx, rdi, r8, flags.
    .global format_bdaddr
    .type   format_bdaddr, @function
format_bdaddr:
    leaq    digits(%rip), %r8
    movl    $5, %ecx
.Loctet:
    movzbl  (%rsi,%rcx), %edx
    movl    %edx, %eax
    shrl    $4, %eax
    movb    (%r8,%rax), %al
    stosb
    andl    $15, %edx
    movb    (%r8,%rdx), %al
    stosb
    decl    %ecx
    js      .Lfinish
    movb    $58, %al
    stosb
    jmp     .Loctet
.Lfinish:
    movb    $0, (%rdi)
    ret
    .size   format_bdaddr, .-format_bdaddr

    .section .note.GNU-stack,"",@progbits
