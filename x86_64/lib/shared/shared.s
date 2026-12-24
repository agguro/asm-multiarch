# =============================================================================
# Project:      asm-linux-maintenance
# File:         shared.s
# Source:       nasm-archive/examples/libraries/shared/shared.asm
# Description:  Contrast exported, local and external data in a shared object.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .data
    .global versionstring1
    .type   versionstring1, @object
versionstring1:
    .asciz  "sharedlib version 1.0.0.0 by agguro residing in .data section of program\n"
    .size   versionstring1, .-versionstring1

    # A dynamic relocation initializes this pointer before RELRO protection.
    .section .data.rel.ro,"aw",@progbits
    .balign 8
.Lmajor:
    .quad   glib_major_version

    .section .rodata
.Lversion_number:
    .short  1, 0, 0, 0
.Lversionstring2:
    .asciz  "sharedlib version 1.0.0.0 by agguro residing in .rodata section of library\n"
    .balign 8
.Lshort_version:
    .quad   1
.Lformat:
    .asciz  "%s"

    .section .text

# Function:     .Lmajor_pointer
# Input:        None. Local to this shared object.
# Output:       rax = pointer from the relocated data slot.
# Clobbers:     rax.
    .type   .Lmajor_pointer, @function
.Lmajor_pointer:
    leaq    .Lmajor(%rip), %rax
    movq    (%rax), %rax
    ret
    .size   .Lmajor_pointer, .-.Lmajor_pointer

# Function:     getversion
# Input:        None.
# Output:       rax = unsigned GLib major version, zero on path mismatch.
# Clobbers:     rax, rdx and flags.
    .global getversion
    .type   getversion, @function
getversion:
    subq    $8, %rsp
    call    .Lmajor_pointer
    addq    $8, %rsp
    movl    (%rax), %edx                # GLib exports a guint, not a pointer
    movq    glib_major_version@GOTPCREL(%rip), %rax
    movl    (%rax), %eax
    cmpl    %eax, %edx
    je      .Lsame
    xorl    %eax, %eax
.Lsame:
    ret
    .size   getversion, .-getversion

# Function:     getversionstring1
# Input:        None.
# Output:       rax = borrowed pointer to the exported writable string.
# Clobbers:     rax.
    .global getversionstring1
    .type   getversionstring1, @function
getversionstring1:
    movq    versionstring1@GOTPCREL(%rip), %rax
    ret
    .size   getversionstring1, .-getversionstring1

# Function:     getversionstring2
# Input:        None.
# Output:       rax = borrowed pointer to the library's local read-only string.
# Clobbers:     rax.
    .global getversionstring2
    .type   getversionstring2, @function
getversionstring2:
    leaq    .Lversionstring2(%rip), %rax
    ret
    .size   getversionstring2, .-getversionstring2

# Function:     printversionstring1
# Input:        None. The exported string must remain NUL-terminated.
# Output:       eax = printf byte count or a negative error result.
# Clobbers:     SysV volatile registers and flags.
    .global printversionstring1
    .type   printversionstring1, @function
printversionstring1:
    movq    versionstring1@GOTPCREL(%rip), %rsi
    leaq    .Lformat(%rip), %rdi         # Treat mutable bytes as data
    xorl    %eax, %eax                  # No vector arguments
    jmp     printf@PLT
    .size   printversionstring1, .-printversionstring1

# Function:     printversionstring2
# Input:        None.
# Output:       eax = printf byte count or a negative error result.
# Clobbers:     SysV volatile registers and flags.
    .global printversionstring2
    .type   printversionstring2, @function
printversionstring2:
    leaq    .Lversionstring2(%rip), %rsi
    leaq    .Lformat(%rip), %rdi
    xorl    %eax, %eax
    jmp     printf@PLT
    .size   printversionstring2, .-printversionstring2

    .section .note.GNU-stack,"",@progbits
