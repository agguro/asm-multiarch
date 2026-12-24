# =============================================================================
# Project:      asm-linux-maintenance
# File:         bubblesort.s
# Author:       Agguro (original demonstration, 2012)
# Description:  Show signed arrays before and after each selected algorithm.
#   Build the report in a fixed buffer sized from the selected dataset.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    FIELD, 21               # 20 decimal columns and newline

    .section .data
    .balign 8
    .type   array, @object
array:
    .if     DESCENDING
    .quad   9223372036854775807, 15421441199845202, 75, 15, 0
    .quad   -854, -7854, -48545825, -9223372036854775808
    .else
    .quad   154, 2144, 119, 98, 4, 520, 2, 75, 15, 0
    .quad   -85, -4, -78, -54, -485, -458, -25, -92, -233, 720
    .quad   368, 547, 758, 8, -233, 72, -36, 854, -775, 807
    .endif
array_end:
    .size   array, .-array
    .equ    COUNT, (.-array)/8

    .section .rodata
heading:
    .ascii  "Bubblesort Algorithm - Agguro 2012\nOptimization step: "
    .if     STEP == 0
    .ascii  "no optimization"
    .elseif STEP == 1
    .ascii  "n-th pass finds the n-th largest elements"
    .else
    .ascii  "no check after last swap"
    .endif
    .ascii  "\nThe UNSORTED array:\n-------------------\n"
sorted:
    .ascii  "\nThe SORTED array:\n-----------------\n"
iterations:
    .ascii  "\nNumber of iterations: "
swaps:
    .ascii  "Number of swaps     : "
finish:
    .ascii  "\n"
    .equ    REPORT_SIZE, (.-heading)+(2*COUNT+2)*FIELD

    .section .bss
    .type   report, @object
report:
    .skip   REPORT_SIZE
    .size   report, .-report

    .section .text
    .p2align 2

# Copy one contiguous label interval into the report cursor s0.
    .macro  label_text begin, end
    lla     t0, \begin
    lla     t1, \end
.Ltext\@:
    lbu     t2, 0(t0)
    sb      t2, 0(s0)
    addi    t0, t0, 1
    addi    s0, s0, 1
    bne     t0, t1, .Ltext\@
    .endm
    .macro  show_array
    lla     s1, array
    lla     s2, array_end
.Litem\@:
    ld      a0, 0(s1)
    call    .Lfield
    addi    s1, s1, 8

    bne     s1, s2, .Litem\@
    .endm

# No inputs. s0 tracks the next byte. s3 and s4 preserve both counts.
# Print one bounded report. Exit one on output error.
    .global _start
    .type   _start, @function
_start:
    lla     s0, report
    label_text heading, sorted
    show_array
    lla     a0, array
    lla     a1, array_end
    sub     a1, a1, a0
    srli    a1, a1, 3
    call    bubble_sort
    mv      s3, a0
    mv      s4, a1
    label_text sorted, iterations
    show_array
    label_text iterations, swaps
    mv      a0, s3
    call    .Lfield
    label_text swaps, finish
    mv      a0, s4
    call    .Lfield
    li      t0, 10
    sb      t0, 0(s0)
    li      a0, STDOUT
    lla     a1, report
    sub     a2, s0, a1
    addi    a2, a2, 1
    call    write_span
    sltz    a0, a0
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Private convention. Format signed a0 right-aligned in 20 columns and
# append LF. Advance s0 by FIELD. Clobber a0 and t0-t5. The unsigned
# magnitude of INT64_MIN survives negation modulo 2^64.
    .type   .Lfield, @function
.Lfield:
    addi    t0, s0, 20
    li      t1, 10
    sb      t1, 0(t0)
    sltz    t2, a0
    beqz    t2, .Ldigit
    neg     a0, a0
.Ldigit:
    remu    t3, a0, t1
    divu    a0, a0, t1
    addi    t3, t3, '0'
    addi    t0, t0, -1
    sb      t3, 0(t0)
    bnez    a0, .Ldigit
    beqz    t2, .Lpad
    li      t3, '-'
    addi    t0, t0, -1
    sb      t3, 0(t0)
.Lpad:
    beq     t0, s0, .Lend
    li      t3, ' '
    addi    t0, t0, -1
    sb      t3, 0(t0)
    j       .Lpad
.Lend:
    addi    s0, s0, FIELD
    ret
    .size   .Lfield, .-.Lfield

    .section .note.GNU-stack,"",@progbits
