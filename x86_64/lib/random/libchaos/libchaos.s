# =============================================================================
# Project:      asm-linux-maintenance
# File:         libchaos.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Constant return value for testing a generator interface.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     init_entropy
# Input:        rdi = ignored seed.
# Output:       None. The dummy provider has no state.
# Clobbers:     None.
    .global init_entropy
    .type   init_entropy, @function
init_entropy:
    ret
    .size   init_entropy, .-init_entropy

# Function:     get_random_number
# Input:        None.
# Output:       rax = full sentinel, eax = 0xcafebabe for dword callers.
# Clobbers:     None beyond the result.
    .global get_random_number
    .type   get_random_number, @function
get_random_number:
    movabsq $0xdeadbeefcafebabe, %rax
    ret
    .size   get_random_number, .-get_random_number

    .section .note.GNU-stack,"",@progbits
