# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Walk Linux getdents64 batches for the current directory. Compare
#               the archive's rotated hexadecimal fields and reversed type bits
#               with library formatting and direct sparse type indexing.
# Memory Layout:
#   Each batch and scratch record have equal capacity. A record begins with
#   two quadwords, a length word and a type byte. Its name must include a NUL
#   inside the record, before any alignment padding.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux/file.inc"
    .equ    SYS_GETDENTS64, 61
    .include "linux.inc"
    .equ    O_DIRECTORY, 0x10000
    .equ    D_OFF, 8
    .equ    D_RECLEN, 16
    .equ    D_TYPE, 18
    .equ    D_NAME, 19
    .equ    TYPE_WIDTH, 18
    .if ARCHIVE
    .equ    CAPACITY, 1024
    .else
    .equ    CAPACITY, 4096
    .endif

    .section .bss
    .balign 16
.Lbatch:
    .skip   CAPACITY
.Lentry:
    .skip   CAPACITY
.Ldigits:
    .skip   20                      # Maximum decimal length of a quadword

    .section .rodata
.Lpath:
    .asciz  "."
.Lline:
    .fill   105, 1, 45
.Llf:
    .byte   10
.Lheading:
    .if ARCHIVE
    .ascii  "     inode        |   next entry     |  record length  |       filetype             |  filename  \n"
    .else
    .ascii  "  inode   |   next entry     | record length |        filetype          |  filename  \n"
    .endif
.Lheading_end:
.Ltotal:
    .if ARCHIVE
    .ascii  "                        Total length |  "
    .else
    .ascii  "                  Total length |"
    .endif
.Ltotal_end:
.Lspaces:
    .ascii  "       "
.Lseparator:
    .ascii  " | "
.Lbar:
    .ascii  "|"
.Lunknown:
    .ascii  "unknown           "
.Lfifo:
    .ascii  "named pipe        "
.Lcharacter:
    .ascii  "character device  "
.Ldirectory:
    .ascii  "directory         "
.Lblock:
    .ascii  "block device      "
.Lregular:
    .ascii  "regular file      "
.Llink:
    .ascii  "symbolic link     "
.Lsocket:
    .ascii  "unix domain socket"
.Lwithout:
    .ascii  "entry without type"

# Relative offsets keep the lookup table read-only in a PIE.
    .balign 4
.Ltypes:
    .if ARCHIVE
    .long   .Lunknown-.Ltypes, .Lregular-.Ltypes, .Ldirectory-.Ltypes
    .long   .Lsocket-.Ltypes, .Lcharacter-.Ltypes, .Llink-.Ltypes
    .long   .Lblock-.Ltypes, .Lwithout-.Ltypes, .Lfifo-.Ltypes
    .else
    .long   .Lunknown-.Ltypes, .Lfifo-.Ltypes, .Lcharacter-.Ltypes
    .long   .Lunknown-.Ltypes, .Ldirectory-.Ltypes, .Lunknown-.Ltypes
    .long   .Lblock-.Ltypes, .Lunknown-.Ltypes, .Lregular-.Ltypes
    .long   .Lunknown-.Ltypes, .Llink-.Ltypes, .Lunknown-.Ltypes
    .long   .Lsocket-.Ltypes, .Lunknown-.Ltypes, .Lwithout-.Ltypes
    .endif
.Ltypes_end:

    .section .text
# Fixed fields and formatted numbers share the same checked writer.
    .macro  emit label, count=0
    lla     a1, \label
    .if     \count
    li      a2, \count
    .else
    lla     a2, \label\()_end
    sub     a2, a2, a1
    .endif
    call    .Loutput
    bltz    a0, .Lerror
    .endm

    .macro  number width, converter=u64toa
    lla     a1, .Ldigits
    .if     ARCHIVE
    li      a2, \width
    call    .Lrotate
    .else
    li      a2, 20
    call    \converter
    bnez    a0, .Lerror
    .endif
    call    .Loutput
    bltz    a0, .Lerror
    .endm

    .p2align 2
# Linux entry, current directory. Keep fd in s1, running byte total
# in s2, batch cursor and remaining length in s3 and s4. Output raw
# names. Exit 1 for any malformed record or reported syscall failure.
    .global _start
    .type   _start, @function
_start:
    li      a0, AT_FDCWD
    lla     a1, .Lpath
    li      a2, O_DIRECTORY
    li      a3, 0
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lfailure
    mv      s1, a0
    li      s2, 0
    lla     s5, .Lentry
    emit    .Lline, 106
    emit    .Lheading
    emit    .Lline, 106
.Lread:
    mv      a0, s1
    lla     a1, .Lbatch
    li      a2, CAPACITY
    li      a7, SYS_GETDENTS64
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lerror
    beqz    a0, .Lfooter
    add     s2, s2, a0
    bltu    s2, a0, .Lerror
    mv      s3, a1
    mv      s4, a0
.Lrecord:
    li      t6, (D_NAME+1)
    bltu    s4, t6, .Lerror
    lhu     t0, D_RECLEN(s3)
    li      t6, (D_NAME+1)
    bltu    t0, t6, .Lerror
    bgtu    t0, s4, .Lerror
    sub     s4, s4, t0
    li      t1, 0
.Lcopy:
    lbu     t2, 0(s3)
    addi    s3, s3, 1               # Advance by reclen. d_off is a cookie.
    add     t3, s5, t1
    sb      t2, 0(t3)
    addi    t1, t1, 1
    bltu    t1, t0, .Lcopy
    li      s6, D_NAME
.Lscan:
    bgeu    s6, t0, .Lerror
    add     t1, s5, s6
    lbu     t1, 0(t1)
    beqz    t1, .Lname_end
    addi    s6, s6, 1
    j       .Lscan
.Lname_end:
    addi    s6, s6, -D_NAME
    beq     s6, zero, .Lerror
    emit    .Lspaces, 1
    ld      a0, 0(s5)
    number  16
    emit    .Lseparator, 3
    ld      a0, D_OFF(s5)
    number  16, u64tohex
    emit    .Lseparator, 2
    emit    .Lspaces, 6
    lhu     a0, D_RECLEN(s5)
    number  4
    .if     ARCHIVE
    emit    .Lspaces, 7
    emit    .Lbar, 1
    emit    .Lspaces, 2
    lbu     a0, D_TYPE(s5)
    number  2
    emit    .Lspaces, 4
    .else
    emit    .Lseparator, 3
    .endif
    lbu     t0, D_TYPE(s5)
    .if     ARCHIVE
# Reverse the low four bits to pack the nine Linux type indices.
    li      t6, 15
    bgtu    t0, t6, .Lunknown_type
    li      t1, 0
    .rept   4
    andi    t2, t0, 1
    slli    t1, t1, 1
    or      t1, t1, t2
    srli    t0, t0, 1
    .endr
    mv      t0, t1
    .endif
    lla     t6, .Ltypes_end
    lla     t2, .Ltypes
    sub     t6, t6, t2
    srli    t6, t6, 2
    bltu    t0, t6, .Ltype
.Lunknown_type:
    li      t0, 0
.Ltype:
    lla     a1, .Ltypes
    slli    t0, t0, 2
    add     t0, a1, t0
    lw      t1, 0(t0)
    add     a1, a1, t1
    li      a2, TYPE_WIDTH
    call    .Loutput
    bltz    a0, .Lerror
    .if     ARCHIVE
    emit    .Lspaces, 2
    emit    .Lbar, 1
    emit    .Lspaces, 2
    .else
    emit    .Lbar, 1
    emit    .Lspaces, 1
    .endif
    addi    a1, s5, D_NAME
    mv      a2, s6
    call    .Loutput
    bltz    a0, .Lerror
    emit    .Llf, 1
    bnez    s4, .Lrecord
    j       .Lread
.Lfooter:
    emit    .Lline, 106
    emit    .Ltotal
    mv      a0, s2
    number  16
    emit    .Llf, 1
    li      s2, 0
    j       .Lclose
.Lerror:
    li      s2, 1
.Lclose:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    bnez    a0, .Lfailure
    mv      a0, s2
    j       .Lexit
.Lfailure:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Print positive a2 bytes from a1. Return nonnegative or negative errno
# in a0. Clobbers LP64D volatile state.
    .type   .Loutput, @function
.Loutput:
    li      a0, STDOUT
    .if     ARCHIVE
    addi    sp, sp, -32
    sd      ra, 8(sp)
    sd      s1, 16(sp)
    sd      s2, 24(sp)
    mv      s1, a1
    mv      s2, a2
.Lbyte:
    li      a0, STDOUT
    mv      a1, s1
    li      a2, 1
    call    write_span
    bltz    a0, .Lreturn
    addi    s1, s1, 1
    addi    s2, s2, -1
    bne     s2, zero, .Lbyte
.Lreturn:
    ld      s1, 16(sp)
    ld      s2, 24(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    ret
    .else
    tail    write_span
    .endif
    .size   .Loutput, .-.Loutput

    .if     ARCHIVE
# Rotate a0 into a2 uppercase digits at a1. Preserve pointer and width.
# Width 2, 4 or 16 aligns the first nibble before the loop.
    .type   .Lrotate, @function
.Lrotate:
    slli    t0, a2, 2
    srl     t1, a0, t0
    neg     t0, t0
    sll     a0, a0, t0
    or      a0, a0, t1
    li      t0, 0
.Lnibble:
    srli    t1, a0, 60
    slli    a0, a0, 4
    or      a0, a0, t1
    andi    t1, a0, 15
    addi    t2, t1, 7
    li      t6, 9
    bleu    t1, t6, .Lencode
    mv      t1, t2
.Lencode:
    addi    t1, t1, '0'
    add     t2, a1, t0
    sb      t1, 0(t2)
    addi    t0, t0, 1
    bltu    t0, a2, .Lnibble
    ret
    .size   .Lrotate, .-.Lrotate
    .endif

    .section .note.GNU-stack,"",@progbits
