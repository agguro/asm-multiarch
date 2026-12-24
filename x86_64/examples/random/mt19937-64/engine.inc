# =============================================================================
# Project:      asm-linux-maintenance
# File:         engine.inc
# Description:  MT19937-64 scalar expansion, two twist loops and tempering.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       Takuji Nishimura and Makoto Matsumoto, C version 2004/9/29.
# =============================================================================

    .equ    offset, 156
    .equ    matrix, 0xb5026f5aa96619e9
    .equ    multiplier, 6364136223846793005

    .section .text

# Function:     init_genrand64
# Input:        rdi = unsigned seed.
# Output:       Fill state and mark the first twist due.
# Clobbers:     rax, rcx, rdx, rsi, r8, flags.
    .type   init_genrand64, @function
init_genrand64:
    leaq    state(%rip), %rsi
    movq    %rdi, (%rsi)
    movl    $1, %ecx
    movabsq $multiplier, %r8
.Lfill:
    movq    -8(%rsi,%rcx,8), %rax
    movq    %rax, %rdx
    shrq    $62, %rdx
    xorq    %rdx, %rax
    imulq   %r8, %rax
    addq    %rcx, %rax
    movq    %rax, (%rsi,%rcx,8)
    incl    %ecx
    cmpl    $state_size, %ecx
    jb      .Lfill
    movq    $state_size, index(%rip)
    ret
    .size   init_genrand64, .-init_genrand64

# Function:     GenerateNumbers
# Input:        312 initialized state words.
# Output:       Replace state in place without advancing the index.
# Clobbers:     rax, rcx, rdx, rsi, r8-r11, flags.
    .type   GenerateNumbers, @function
GenerateNumbers:
    leaq    state(%rip), %rsi
    movabsq $matrix, %r11
    xorl    %ecx, %ecx
    .ifdef  wide
    # Subtree adaptation wraps both indices explicitly in one loop.
.Lword:
    leal    1(%rcx), %r8d
    cmpl    $state_size, %r8d
    jb      .Lcombine
    xorl    %r8d, %r8d
.Lcombine:
    movq    (%rsi,%rcx,8), %rax
    andq    $-2147483648, %rax
    movl    (%rsi,%r8,8), %edx
    andl    $0x7fffffff, %edx
    orq     %rdx, %rax
    shrq    $1, %rax
    jnc     .Lother
    xorq    %r11, %rax
.Lother:
    leal    offset(%rcx), %r8d
    cmpl    $state_size, %r8d
    jb      .Lmix
    subl    $state_size, %r8d
.Lmix:
    xorq    (%rsi,%r8,8), %rax
    movq    %rax, (%rsi,%rcx,8)
    incl    %ecx
    cmpl    $state_size, %ecx
    jb      .Lword
    .else
    # Archive splits at the wrap point and handles the last word separately.
    .macro  twist displacement, final=0
    movq    (%rsi,%rcx,8), %rax
    andq    $-2147483648, %rax
    .if     \final
    movl    (%rsi), %edx
    .else
    movl    8(%rsi,%rcx,8), %edx
    .endif
    andl    $0x7fffffff, %edx
    orq     %rdx, %rax
    shrq    $1, %rax
    jnc     1f
    xorq    %r11, %rax
1:
    xorq    8*(\displacement)(%rsi,%rcx,8), %rax
    movq    %rax, (%rsi,%rcx,8)
    incl    %ecx
    .endm
.Lforward:
    twist   offset
    cmpl    $state_size-offset, %ecx
    jb      .Lforward
.Lwrapped:
    twist   offset-state_size
    cmpl    $state_size-1, %ecx
    jb      .Lwrapped
    twist   offset-state_size, 1
    .endif
    ret
    .size   GenerateNumbers, .-GenerateNumbers

# Function:     ExtractNumber / genrand64_int64
# Input:        Internal state and next index. Sentinel 313 seeds with 5489.
# Output:       rax = full tempered word. Advance index.
# Clobbers:     rcx, rdx, rsi, rdi, r8-r11, flags.
    .type   ExtractNumber, @function
    .set    genrand64_int64, ExtractNumber
ExtractNumber:
    movq    index(%rip), %rcx
    cmpq    $state_size, %rcx
    jb      .Lextract
    subq    $8, %rsp
    cmpq    $state_size+1, %rcx
    jne     .Lrefresh
    movl    $5489, %edi
    call    init_genrand64
.Lrefresh:
    call    GenerateNumbers
    addq    $8, %rsp
    xorl    %ecx, %ecx
.Lextract:
    leaq    state(%rip), %rsi
    movq    (%rsi,%rcx,8), %rax
    incq    %rcx
    movq    %rcx, index(%rip)
    movq    %rax, %rdx
    shrq    $29, %rdx
    movabsq $0x5555555555555555, %rcx
    andq    %rcx, %rdx
    xorq    %rdx, %rax
    movq    %rax, %rdx
    shlq    $17, %rdx
    movabsq $0x71d67fffeda60000, %rcx
    andq    %rcx, %rdx
    xorq    %rdx, %rax
    movq    %rax, %rdx
    shlq    $37, %rdx
    movabsq $0xfff7eee000000000, %rcx
    andq    %rcx, %rdx
    xorq    %rdx, %rax
    movq    %rax, %rdx
    shrq    $43, %rdx
    xorq    %rdx, %rax
    ret
    .size   ExtractNumber, .-ExtractNumber
