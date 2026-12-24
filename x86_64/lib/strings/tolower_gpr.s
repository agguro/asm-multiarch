# =============================================================================
# Project:      asm-linux-maintenance
# File:         tolower_gpr.s
# Description:
#   Lowercase ASCII letters with scalar comparison masks.
# Architecture: x86_64 | Linux SysV ABI | baseline | AT&T Syntax
# =============================================================================

    .section .text

# Function:     tolower_gpr
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, rcx, r8-r10 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global tolower_gpr
    .type   tolower_gpr, @function
tolower_gpr:
    movq    %rdi, %rax          # Save original pointer for return
.Lscan:
    movb    (%rdi), %dl         # Load character
    testb   %dl, %dl            # Check NULL
    jz      .Ldone

    # Range check: 'A' (65) to 'Z' (90)
    cmpb    $'A', %dl
    setae   %cl                 # cl = 1 if char >= 'A'
    cmpb    $'Z', %dl
    setbe   %ch                 # ch = 1 if char <= 'Z'
    andb    %ch, %cl            # cl = 1 if ('A' <= char <= 'Z')
    negb    %cl                 # cl = 0xFF (mask) if alpha, 0x00 if not

    # Set bit 5 if mask is 0xFF
    andb    $0x20, %cl          # cl = 0x20 if alpha, 0x00 if not
    orb     %cl, (%rdi)         # Set bit 5 in-place if alpha

    incq    %rdi
    jmp     .Lscan
.Ldone:
    ret
    .size   tolower_gpr, .-tolower_gpr
    .section .note.GNU-stack, "", @progbits
