# =============================================================================
# Project:      asm-linux-maintenance
# File:         timed.inc
# Description:  Output and elapsed wall time for Agguro's 2013 math examples.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_CLOCK_GETTIME, 113
    .equ    CLOCK_REALTIME, 0
    .section .bss
    .balign 8
begin_time:
    .skip   16
end_time:
    .skip   16
digits:
    .skip   39
digits_end:
    .section .rodata
point:
    .ascii  "."
point_end:

# Output and conversion use volatile registers. Keep live state in s1-s8.
    .macro  output
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lerror
    .endm
    .macro  literal name
    lla     a1, \name
    lla     a2, \name\()_end
    sub     a2, a2, a1
    output
    .endm
    .macro  convert low, high=zero
    mv      a0, \low
    mv      a1, \high
    lla     a2, digits_end
    call    decimal128
    mv      a2, a1
    mv      a1, a0
    .endm
    .macro  number low, high=zero
    convert \low, \high
    output
    .endm
    .macro  timestamp dest
    li      a0, CLOCK_REALTIME
    lla     a1, \dest
    li      a7, SYS_CLOCK_GETTIME
    ecall
    bnez    a0, .Lerror
    .endm

# Use s9 and s10 for elapsed seconds and nanoseconds at process entry.
    .macro  duration
    lla     a0, begin_time
    ld      a1, 0(a0)
    ld      a2, 8(a0)
    lla     a0, end_time
    ld      s9, 0(a0)
    ld      s10, 8(a0)
    sub     s9, s9, a1
    sub     s10, s10, a2
    bgez    s10, .Lseconds
    addi    s9, s9, -1
    li      a0, 1000000000      # Borrow one billion nanoseconds
    add     s10, s10, a0
.Lseconds:
    bltz    s9, .Lerror             # Reject backwards wall time
    number  s9
    literal point
    convert s10
    li      a3, '0'
.Lpad:
    li      t6, 9
    bgeu    a2, t6, .Lfraction
    addi    a1, a1, -1
    sb      a3, 0(a1)
    addi    a2, a2, 1
    j       .Lpad
.Lfraction:
    output
    .endm
