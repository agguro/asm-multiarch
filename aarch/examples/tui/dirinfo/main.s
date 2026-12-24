// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Walk Linux getdents64 batches for the current directory. Compare
//               the archive's rotated hexadecimal fields and reversed type bits
//               with library formatting and direct sparse type indexing.
// Memory Layout:
//   Each batch and scratch record have equal capacity. A record begins with
//   two quadwords, a length word and a type byte. Its name must include a NUL
//   inside the record, before any alignment padding.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux/file.inc"
    .equ    SYS_GETDENTS64, 61
    .include "linux.inc"
    .equ    O_DIRECTORY, 0x4000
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
    .skip   20                          // Maximum decimal length of a quadword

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
    .equ    HEADING_SIZE, .-.Lheading
.Ltotal:
    .if ARCHIVE
    .ascii  "                        Total length |  "
    .else
    .ascii  "                  Total length |"
    .endif
    .equ    TOTAL_SIZE, .-.Ltotal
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

    // Relative offsets keep the lookup table read-only in a PIE.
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
    .equ    TYPE_COUNT, (.-.Ltypes)/4

    .section .text
// Fixed fields and formatted numbers share the same checked writer.
    .macro  emit label, count
    adr     x1, \label
    mov     x2, #\count
    bl      .Loutput
    tbnz    x0, #63, .Lerror
    .endm

    .macro  number width, converter=u64toa
    adr     x1, .Ldigits
    .if     ARCHIVE
    mov     x2, #\width
    bl      .Lrotate
    .else
    mov     x2, #20
    bl      \converter
    cbnz    x0, .Lerror
    .endif
    bl      .Loutput
    tbnz    x0, #63, .Lerror
    .endm

    .p2align 2
// Linux entry, current directory. Keep fd in x19, running byte total
// in x20, batch cursor and remaining length in x21 and x22. Output raw
// names. Exit 1 for any malformed record or reported syscall failure.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #AT_FDCWD
    adr     x1, .Lpath
    mov     x2, #O_DIRECTORY
    mov     x3, #0
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lfailure
    mov     x19, x0
    mov     x20, #0
    adr     x23, .Lentry
    emit    .Lline, 106
    emit    .Lheading, HEADING_SIZE
    emit    .Lline, 106
.Lread:
    mov     x0, x19
    adr     x1, .Lbatch
    mov     x2, #CAPACITY
    mov     x8, #SYS_GETDENTS64
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lerror
    cbz     x0, .Lfooter
    adds    x20, x20, x0
    b.cs    .Lerror
    mov     x21, x1
    mov     x22, x0
.Lrecord:
    cmp     x22, #(D_NAME+1)
    b.lo    .Lerror
    ldrh    w9, [x21, #D_RECLEN]
    cmp     x9, #(D_NAME+1)
    b.lo    .Lerror
    cmp     x9, x22
    b.hi    .Lerror
    sub     x22, x22, x9
    mov     x10, #0
.Lcopy:
    ldrb    w11, [x21], #1          // Advance by reclen. d_off is a cookie.
    strb    w11, [x23, x10]
    add     x10, x10, #1
    cmp     x10, x9
    b.lo    .Lcopy
    mov     x24, #D_NAME
.Lscan:
    cmp     x24, x9
    b.hs    .Lerror
    ldrb    w10, [x23, x24]
    cbz     w10, .Lname_end
    add     x24, x24, #1
    b       .Lscan
.Lname_end:
    subs    x24, x24, #D_NAME
    b.eq    .Lerror
    emit    .Lspaces, 1
    ldr     x0, [x23]
    number  16
    emit    .Lseparator, 3
    ldr     x0, [x23, #D_OFF]
    number  16, u64tohex
    emit    .Lseparator, 2
    emit    .Lspaces, 6
    ldrh    w0, [x23, #D_RECLEN]
    number  4
    .if     ARCHIVE
    emit    .Lspaces, 7
    emit    .Lbar, 1
    emit    .Lspaces, 2
    ldrb    w0, [x23, #D_TYPE]
    number  2
    emit    .Lspaces, 4
    .else
    emit    .Lseparator, 3
    .endif
    ldrb    w9, [x23, #D_TYPE]
    .if     ARCHIVE
    // Reverse the low four bits to pack the nine Linux type indices.
    cmp     w9, #15
    csel    w9, w9, wzr, ls
    rbit    w9, w9
    lsr     w9, w9, #28
    .endif
    cmp     w9, #TYPE_COUNT
    csel    w9, w9, wzr, lo
    adr     x1, .Ltypes
    ldrsw   x10, [x1, x9, lsl #2]
    add     x1, x1, x10
    mov     x2, #TYPE_WIDTH
    bl      .Loutput
    tbnz    x0, #63, .Lerror
    .if     ARCHIVE
    emit    .Lspaces, 2
    emit    .Lbar, 1
    emit    .Lspaces, 2
    .else
    emit    .Lbar, 1
    emit    .Lspaces, 1
    .endif
    add     x1, x23, #D_NAME
    mov     x2, x24
    bl      .Loutput
    tbnz    x0, #63, .Lerror
    emit    .Llf, 1
    cbnz    x22, .Lrecord
    b       .Lread
.Lfooter:
    emit    .Lline, 106
    emit    .Ltotal, TOTAL_SIZE
    mov     x0, x20
    number  16
    emit    .Llf, 1
    mov     w20, #0
    b       .Lclose
.Lerror:
    mov     w20, #1
.Lclose:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    x0, .Lfailure
    mov     w0, w20
    b       .Lexit
.Lfailure:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Print positive x2 bytes from x1. Return nonnegative or negative errno
// in x0. Clobbers AAPCS64 volatile state.
    .type   .Loutput, %function
.Loutput:
    mov     w0, #STDOUT
    .if     ARCHIVE
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x1
    mov     x20, x2
.Lbyte:
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #1
    bl      write_span
    tbnz    x0, #63, .Lreturn
    add     x19, x19, #1
    subs    x20, x20, #1
    b.ne    .Lbyte
.Lreturn:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret
    .else
    b       write_span
    .endif
    .size   .Loutput, .-.Loutput

    .if     ARCHIVE
// Rotate x0 into x2 uppercase digits at x1. Preserve pointer and width.
// Width 2, 4 or 16 aligns the first nibble before the loop.
    .type   .Lrotate, %function
.Lrotate:
    lsl     x9, x2, #2
    ror     x0, x0, x9
    mov     x9, #0
.Lnibble:
    ror     x0, x0, #60
    and     w10, w0, #15
    add     w11, w10, #7
    cmp     w10, #9
    csel    w10, w11, w10, hi
    add     w10, w10, #'0'
    strb    w10, [x1, x9]
    add     x9, x9, #1
    cmp     x9, x2
    b.lo    .Lnibble
    ret
    .size   .Lrotate, .-.Lrotate
    .endif

    .section .note.GNU-stack,"",%progbits
