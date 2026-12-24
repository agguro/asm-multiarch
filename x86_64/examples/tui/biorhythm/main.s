# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Evaluate three illustrative sine cycles for a YYYYMMDD argument.
#               Count Gregorian days to the current UTC date, then round each
#               x87 result to an integer percentage.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_GETTIMEOFDAY, 96
    .equ    SYS_EXIT, 60
    .equ    SECONDS_PER_DAY, 86400
    .equ    EPOCH_INDEX, 719468         # Days from 0000-03-01 to 1970-01-01
    .equ    LABEL_SIZE, 17

    .section .rodata
.Lusage:
    .ascii  "Usage: ./biorhythm YYYYMMDD\n"
    .equ    USAGE_SIZE, .-.Lusage
.Linvalid_text:
    .ascii  "Error: Invalid date format. Use YYYYMMDD.\n"
    .equ    ERROR_SIZE, .-.Linvalid_text
.Lheading:
    .ascii  "--- Biorhythm Status for Today ---\n"
    .equ    HEADING_SIZE, .-.Lheading
.Llabels:
    .ascii  "Physical Energy: "
    .ascii  "Emotional Mood:  "
    .ascii  "Intellectual:    "
    .balign 8
.Ltau:
    .double 6.283185307179586
.Lscale:
    .double 100.0
.Lperiods:
    .double 23.0, 28.0, 33.0

    .section .bss
    .balign 8
.Ltimeval:
    .skip   16                          # Two native longs, seconds first
.Lelapsed:
    .skip   8

    .section .text

# Function:     _start
# Input:        Initial Linux stack, exactly one Gregorian date argument.
# Output:       Exit 0 after writing three waves. Exit 1 for usage, invalid
#               or future dates, clock failure or output failure.
# Clobbers:     Process registers and flags. No return. r12d, r13d and r14d
#               retain year, month and day across the calendar helpers.
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    je      .Lparse
    movl    $1, %edi
    leaq    .Lusage(%rip), %rsi
    movl    $USAGE_SIZE, %edx
    call    write_span
    jmp     .Lfailure

.Lparse:
    movq    16(%rsp), %rsi
    movl    $4, %ecx
    call    .Lparse_digits
    testl   %eax, %eax
    jle     .Linvalid
    movl    %eax, %r12d
    movl    $2, %ecx
    call    .Lparse_digits
    testl   %eax, %eax
    jle     .Linvalid
    cmpl    $12, %eax
    ja      .Linvalid
    movl    %eax, %r13d
    movl    $2, %ecx
    call    .Lparse_digits
    testl   %eax, %eax
    jle     .Linvalid
    cmpb    $0, (%rsi)
    jne     .Linvalid
    movl    %eax, %r14d

    movl    %r13d, %edi
    call    daysinmonth
    cmpl    $2, %r13d
    jne     .Lcheck_day
    movl    %r12d, %edi
    call    is_leapyear
    addl    $28, %eax
.Lcheck_day:
    cmpl    %eax, %r14d
    ja      .Linvalid
    movl    %r12d, %edi
    movl    %r13d, %esi
    movl    %r14d, %edx
    call    .Lday_index
    movl    %eax, %ebx

    movl    $SYS_GETTIMEOFDAY, %eax
    leaq    .Ltimeval(%rip), %rdi
    xorl    %esi, %esi
    syscall
    testq   %rax, %rax
    js      .Lfailure
    movq    .Ltimeval(%rip), %rax
    cqto
    movl    $SECONDS_PER_DAY, %ecx
    idivq   %rcx
    testq   %rdx, %rdx
    jns     .Ltoday
    decq    %rax                        # Floor negative partial UTC days
.Ltoday:
    addq    $EPOCH_INDEX, %rax
    subq    %rbx, %rax
    js      .Linvalid
    movq    %rax, .Lelapsed(%rip)

    movl    $1, %edi
    leaq    .Lheading(%rip), %rsi
    movl    $HEADING_SIZE, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    finit                               # Nearest-even rounding for FISTP
    leaq    .Llabels(%rip), %r12
    leaq    .Lperiods(%rip), %r13
    movl    $3, %r14d
.Lwave:
    movl    $1, %edi
    movq    %r12, %rsi
    movl    $LABEL_SIZE, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfailure

    fildq   .Lelapsed(%rip)
    fmull   .Ltau(%rip)
    fdivl   (%r13)                      # Angle = 2*pi*days / period
    fsin
    fmull   .Lscale(%rip)
    fistpq  .Ltimeval(%rip)             # Reuse seconds slot after clock read
    movq    .Ltimeval(%rip), %rdi
    call    .Lpercentage
    testq   %rax, %rax
    js      .Lfailure
    addq    $LABEL_SIZE, %r12
    addq    $8, %r13
    decl    %r14d
    jnz     .Lwave
    xorl    %edi, %edi
    jmp     .Lexit
.Linvalid:
    movl    $2, %edi
    leaq    .Linvalid_text(%rip), %rsi
    movl    $ERROR_SIZE, %edx
    call    write_span
.Lfailure:
    movl    $1, %edi
.Lexit:
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

# Function:     .Lparse_digits
# Input:        rsi = NUL-terminated argument position, ecx = 2 or 4.
# Output:       eax = value or -1 on short or nondecimal input. Advance rsi
#               only through valid digits so short arguments cannot overrun.
# Clobbers:     rcx, rdx, flags.
    .type   .Lparse_digits, @function
.Lparse_digits:
    xorl    %eax, %eax
.Ldigit:
    movzbl  (%rsi), %edx
    subl    $'0', %edx
    cmpl    $9, %edx
    ja      .Lbad_digit
    imull   $10, %eax
    addl    %edx, %eax
    incq    %rsi
    decl    %ecx
    jnz     .Ldigit
    ret
.Lbad_digit:
    movl    $-1, %eax
    ret
    .size   .Lparse_digits, .-.Lparse_digits

# Function:     .Lday_index
# Input:        edi, esi, edx = valid year (1..9999), month and day.
# Output:       eax = zero-based day index from 0000-03-01.
# Clobbers:     rdi, rsi, rdx, rcx, r8, flags. All terms fit 32 bits.
    .type   .Lday_index, @function
.Lday_index:
    # March starts the year so leap days occur at the end of a full year.
    subl    $3, %esi
    jns     .Lmarch
    addl    $12, %esi
    decl    %edi
.Lmarch:
    leal    -1(%rdx), %r8d
    # Five consecutive months span 153 days. The bias gives the correct
    # start offsets within each group (0, 31, 61, 92, 122).
    imull   $153, %esi, %eax
    addl    $2, %eax
    xorl    %edx, %edx
    movl    $5, %ecx
    divl    %ecx
    addl    %eax, %r8d
    imull   $365, %edi, %eax
    addl    %eax, %r8d
    movl    %edi, %eax
    shrl    $2, %edi
    addl    %edi, %r8d                  # Include fourth years
    xorl    %edx, %edx
    movl    $100, %ecx
    divl    %ecx
    subl    %eax, %r8d                  # Exclude centuries
    shrl    $2, %eax                    # Restore multiples of 400
    addl    %r8d, %eax
    ret
    .size   .Lday_index, .-.Lday_index

# Function:     .Lpercentage
# Input:        rdi = signed integer in -100..100.
# Output:       Write digits, percent sign and LF to stdout. Return write_span
#               byte count or negative errno. No trailing NUL.
# Clobbers:     SysV volatile registers and flags.
    .type   .Lpercentage, @function
.Lpercentage:
    subq    $8, %rsp                    # Aligned call and space for "-100%\n"
    leaq    6(%rsp), %rsi
    movw    $0x0a25, (%rsi)             # Little-endian percent and LF
    movq    %rdi, %rax
    testq   %rax, %rax
    jns     .Lmagnitude
    negq    %rax
.Lmagnitude:
    movl    $10, %ecx
.Ldecimal:
    xorl    %edx, %edx
    divl    %ecx
    addb    $'0', %dl
    decq    %rsi
    movb    %dl, (%rsi)
    testl   %eax, %eax
    jnz     .Ldecimal
    testq   %rdi, %rdi
    jns     .Lwrite
    decq    %rsi
    movb    $'-', (%rsi)
.Lwrite:
    leaq    8(%rsp), %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    addq    $8, %rsp
    ret
    .size   .Lpercentage, .-.Lpercentage

    .section .note.GNU-stack,"",@progbits
