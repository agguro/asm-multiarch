# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper_gpr.s
# Description:
#   Uppercase ASCII letters with scalar comparison masks.
# Architecture: x86_64 | Linux SysV ABI | baseline | AT&T Syntax
# =============================================================================

    .section .text

# Function:     toupper_gpr
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, rcx, r8-r10 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global toupper_gpr
    .type   toupper_gpr, @function
toupper_gpr:
    movq    %rdi, %rax          # Save original pointer for return
.Lscan:
    movb    (%rdi), %dl         # Load character
    testb   %dl, %dl            # Check NULL
    jz      .Ldone

    # Range check: 'a' (97) to 'z' (122)
    cmpb    $'a', %dl
    setae   %cl                 # cl = 1 if >= 'a'
    cmpb    $'z', %dl
    setbe   %ch                 # ch = 1 if <= 'z'
    andb    %ch, %cl            # cl = 1 if ('a' <= char <= 'z')
    negb    %cl                 # cl = 0xFF (mask) if alpha, 0x00 if not

    # Clear bit 5 if mask is 0xFF
    andb    $0x20, %cl          # cl = 0x20 if alpha, 0x00 if not
    subb    %cl, (%rdi)         # Clear bit 5 in-place if alpha

    incq    %rdi
    jmp     .Lscan
.Ldone:
    ret
    .size   toupper_gpr, .-toupper_gpr
    .section .note.GNU-stack, "", @progbits
