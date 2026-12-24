# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Agguro (2013), historical 32-bit Mersenne Twister demonstration.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html
# =============================================================================

    .equ    state_size, 624
    .equ    displacement, 397
    .equ    multiplier, 0x6c078965
    .equ    matrix, 0x9908b0df
    .equ    mask_b, 0x9d2c5680
    .equ    mask_c, 0xefc60000
    .include "../mt_report.inc"

# Function:     Initialize
# Input:        edi = seed, including an explicit zero.
# Output:       Expand 624 dwords, reset index and perform the initial twist.
# Clobbers:     rax, rcx, rdx, rsi, r8-r10, flags.
    .type   Initialize, @function
Initialize:
    movw    $0, index(%rip)
    leaq    state(%rip), %rsi
    movl    %edi, %eax
    movl    %eax, (%rsi)
    movl    $1, %ecx
.Lseed:
    movl    %eax, %edx
    shrl    $30, %edx
    xorl    %edx, %eax
    imull   $multiplier, %eax, %eax
    addl    %ecx, %eax
    movl    %eax, (%rsi,%rcx,4)
    incl    %ecx
    cmpl    $state_size, %ecx
    jb      .Lseed
    jmp     GenerateNumbers
    .size   Initialize, .-Initialize

# Function:     GenerateNumbers
# Input:        Initialized dwords in state.
# Output:       Twist in place. Wrapped references read already updated words.
# Clobbers:     rax, rcx, rdx, rsi, r8-r10, flags.
    .type   GenerateNumbers, @function
GenerateNumbers:
    leaq    state(%rip), %rsi
    movl    $state_size, %r10d
    xorl    %ecx, %ecx
.Ltwist:
    movl    (%rsi,%rcx,4), %r8d
    andl    $0x80000000, %r8d
    leal    1(%rcx), %eax
    xorl    %edx, %edx
    idivl   %r10d
    movl    (%rsi,%rdx,4), %r9d
    andl    $0x7fffffff, %r9d
    orl     %r9d, %r8d
    leal    displacement(%rcx), %eax
    xorl    %edx, %edx
    idivl   %r10d
    movl    (%rsi,%rdx,4), %eax
    shrl    $1, %r8d
    jnc     .Leven
    xorl    $matrix, %eax
.Leven:
    xorl    %r8d, %eax
    andl    $0x7fffffff, %eax           # Retain the archive's state mask
    movl    %eax, (%rsi,%rcx,4)
    incl    %ecx
    cmpl    $state_size, %ecx
    jb      .Ltwist
    ret
    .size   GenerateNumbers, .-GenerateNumbers

# Function:     ExtractNumber
# Input:        Initialized state and word index.
# Output:       eax = tempered low 31 bits, advance index modulo 624.
# Clobbers:     rcx, rdx, rsi, r8-r10, flags.
    .type   ExtractNumber, @function
ExtractNumber:
    movzwl  index(%rip), %ecx
    testl   %ecx, %ecx
    jnz     .Lread
    pushq   %rcx                        # Also twist on the first extraction
    call    GenerateNumbers
    popq    %rcx
.Lread:
    leaq    state(%rip), %rsi
    movl    (%rsi,%rcx,4), %eax
    incl    %ecx
    cmpl    $state_size, %ecx
    jb      .Lsave
    xorl    %ecx, %ecx
.Lsave:
    movw    %cx, index(%rip)
    movl    %eax, %edx
    shrl    $11, %edx
    xorl    %edx, %eax
    movl    %eax, %edx
    shll    $7, %edx
    andl    $mask_b, %edx
    xorl    %edx, %eax
    movl    %eax, %edx
    shll    $15, %edx
    andl    $mask_c, %edx
    xorl    %edx, %eax
    movl    %eax, %edx
    shrl    $18, %edx
    xorl    %edx, %eax
    andl    $0x7fffffff, %eax
    ret
    .size   ExtractNumber, .-ExtractNumber

    .include "../mt_decimal.inc"
