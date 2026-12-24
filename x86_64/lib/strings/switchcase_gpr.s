# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_gpr.s
# Description:
#   Toggle ASCII letter case with scalar comparison masks.
# Architecture: x86_64 | Linux SysV ABI | baseline | AT&T Syntax
# =============================================================================

    .section .text

# Function:     switchcase_gpr
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, rcx, r8-r10 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global switchcase_gpr
    .type   switchcase_gpr, @function
switchcase_gpr:
    movq    %rdi, %rax          # Save original pointer for return
.Lscan:
    movb    (%rdi), %dl         # Load character
    testb   %dl, %dl            # Check NULL
    jz      .Ldone

    # 1. Check A-Z range
    movb    %dl, %cl            # Copy char
    subb    $'A', %cl           # cl = char - 'A'
    cmpb    $25, %cl            # Is it 0-25?
    setbe   %r10b                 # r10b = 1 if 'A'-'Z'

    # 2. Check a-z range
    movb    %dl, %r8b          # Copy char
    subb    $'a', %r8b          # r8b = char - 'a'
    cmpb    $25, %r8b           # Is it 0-25?
    setbe   %r9b                # r9b = 1 if 'a'-'z'

    # 3. Combine masks: (A-Z) OR (a-z)
    orb     %r9b, %r10b           # r10b = 1 if alpha
    negb    %r10b                 # r10b = 0xFF if alpha, 0x00 if not

    # 4. Toggle bit 5 if mask is 0xFF
    andb    $0x20, %r10b          # r10b = 0x20 if alpha, 0x00 if not
    xorb    %r10b, (%rdi)         # Flip bit 5 in-place if alpha

    incq    %rdi
    jmp     .Lscan
.Ldone:
    ret
    .size   switchcase_gpr, .-switchcase_gpr
    .section .note.GNU-stack, "", @progbits
