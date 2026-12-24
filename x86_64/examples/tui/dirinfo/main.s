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
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/file.inc"
    .equ    SYS_GETDENTS64, 217
    .equ    SYS_EXIT, 60
    .equ    O_DIRECTORY, 65536
    .equ    EINTR, 4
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
    .skip   20                          # Maximum decimal length of a quadword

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
    .equ    TYPE_COUNT, (.-.Ltypes)/4

    .section .text

# Inline output from _start. All error branches leave the directory open
# for a single close. Library converters return spans without a terminator.
    .macro emit label, count
    leaq    \label(%rip), %rsi
    movl    $\count, %edx
    call    .Loutput
    testq   %rax, %rax
    js      .Lerror
    .endm

# Input: rdi holds a zero-extended field. Width counts archive hex digits.
    .macro number width, converter=u64toa
    leaq    .Ldigits(%rip), %rsi
    .if ARCHIVE
    movl    $\width, %ecx
    call    .Lrotate
    .else
    movl    $20, %edx
    call    \converter
    testq   %rax, %rax
    jnz     .Lerror
    .endif
    call    .Loutput
    testq   %rax, %rax
    js      .Lerror
    .endm

# Function:     _start
# Input:        Linux process entry, current directory and stdout.
# Output:       Exit 0 after EOF, 1 on invalid record, I/O or close failure.
# Clobbers:     Process registers and flags. No return. r12 = fd, r13 = total,
#               r14 = cursor, r15 = remaining bytes, rbx = current name length.
    .global _start
    .type   _start, @function
_start:
    movl    $SYS_open, %eax
    leaq    .Lpath(%rip), %rdi
    movl    $O_DIRECTORY, %esi          # O_RDONLY is zero
    syscall
    testq   %rax, %rax
    js      .Lfailure
    movl    %eax, %r12d
    xorl    %r13d, %r13d
    emit    .Lline, 106
    emit    .Lheading, HEADING_SIZE
    emit    .Lline, 106

.Lread:
    movl    $SYS_GETDENTS64, %eax
    movl    %r12d, %edi
    leaq    .Lbatch(%rip), %rsi
    movl    $CAPACITY, %edx
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lerror
    jz      .Lfooter
    addq    %rax, %r13
    jc      .Lerror
    movq    %rax, %r15
    movq    %rsi, %r14

.Lrecord:
    cmpq    $D_NAME+1, %r15
    jb      .Lerror
    movzwl  D_RECLEN(%r14), %ecx
    cmpl    $D_NAME+1, %ecx
    jb      .Lerror
    cmpq    %r15, %rcx
    ja      .Lerror
    subq    %rcx, %r15
    movq    %r14, %rsi
    leaq    .Lentry(%rip), %rdi
    rep movsb
    movq    %rsi, %r14                  # Advance by reclen, never by d_off
    movzwl  .Lentry+D_RECLEN(%rip), %ecx
    subl    $D_NAME, %ecx
    leaq    .Lentry+D_NAME(%rip), %rdi
    movq    %rdi, %rbx
    xorl    %eax, %eax
    repne scasb
    jne     .Lerror
    subq    %rbx, %rdi
    cmpq    $1, %rdi
    jbe      .Lerror
    leaq    -1(%rdi), %rbx

    emit    .Lspaces, 1
    movq    .Lentry(%rip), %rdi
    number  16
    emit    .Lseparator, 3
    movq    .Lentry+D_OFF(%rip), %rdi
    number  16, u64tohex
    emit    .Lseparator, 2
    emit    .Lspaces, 6
    movzwl  .Lentry+D_RECLEN(%rip), %edi
    number  4
    .if ARCHIVE
    emit    .Lspaces, 7
    emit    .Lbar, 1
    emit    .Lspaces, 2
    movzbl  .Lentry+D_TYPE(%rip), %edi
    number  2
    emit    .Lspaces, 4
    .else
    emit    .Lseparator, 3
    .endif

    movzbl  .Lentry+D_TYPE(%rip), %eax
    .if ARCHIVE
    # Hacker's Delight bit reversal restricted to four bits. Swap adjacent
    # bits, then pairs. Types 0,1,2,4,6,8,10,12,14 map to 0,8,4,2,6,1,5,3,7.
    cmpl    $15, %eax
    ja      .Lunknown_type
    movb    %al, %ah
    andb    $0x55, %ah
    shlb    $1, %ah
    andb    $0xaa, %al
    shrb    $1, %al
    orb     %ah, %al
    movb    %al, %ah
    andb    $0x33, %ah
    shlb    $2, %ah
    andb    $0xcc, %al
    shrb    $2, %al
    orb     %ah, %al
    movzbl  %al, %eax
    .endif
    cmpl    $TYPE_COUNT, %eax
    jb      .Llookup
.Lunknown_type:
    xorl    %eax, %eax
.Llookup:
    leaq    .Ltypes(%rip), %rsi
    movslq  (%rsi, %rax, 4), %rax
    addq    %rax, %rsi
    movl    $TYPE_WIDTH, %edx
    call    .Loutput
    testq   %rax, %rax
    js      .Lerror
    .if ARCHIVE
    emit    .Lspaces, 2
    emit    .Lbar, 1
    emit    .Lspaces, 2
    .else
    emit    .Lbar, 1
    emit    .Lspaces, 1
    .endif
    leaq    .Lentry+D_NAME(%rip), %rsi
    movq    %rbx, %rdx
    call    .Loutput
    testq   %rax, %rax
    js      .Lerror
    emit    .Llf, 1
    testq   %r15, %r15
    jnz     .Lrecord
    jmp     .Lread

.Lfooter:
    emit    .Lline, 106
    emit    .Ltotal, TOTAL_SIZE
    movq    %r13, %rdi
    number  16
    emit    .Llf, 1
    xorl    %ebx, %ebx
    jmp     .Lclose
.Lerror:
    movl    $1, %ebx
.Lclose:
    movl    %r12d, %edi
    movl    $SYS_close, %eax
    syscall
    testq   %rax, %rax
    js      .Lfailure
    movl    %ebx, %edi
    jmp     .Lexit
.Lfailure:
    movl    $1, %edi
.Lexit:
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

# Function:     .Loutput
# Input:        rsi = readable bytes, rdx = positive length.
# Output:       rax nonnegative on success or negative errno. Writes stdout.
# Clobbers:     Volatile registers and flags. Archive emits one byte per call.
    .type   .Loutput, @function
.Loutput:
    movl    $1, %edi
    .if ARCHIVE
    pushq   %rbp
    pushq   %rbx
    subq    $8, %rsp                    # Align stack for write_span
    movq    %rsi, %rbx
    leaq    (%rsi, %rdx), %rbp
.Lwrite_byte:
    movq    %rbx, %rsi
    movl    $1, %edi
    movl    $1, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lreturn
    incq    %rbx
    cmpq    %rbp, %rbx
    jb      .Lwrite_byte
.Lreturn:
    addq    $8, %rsp
    popq    %rbx
    popq    %rbp
    ret
    .else
    jmp     write_span
    .endif
    .size   .Loutput, .-.Loutput

    .if ARCHIVE
# Function:     .Lrotate
# Input:        rdi = value, rsi = output buffer for ecx digits (2, 4 or 16).
# Output:       rsi unchanged, rdx = length. No terminator.
# Clobbers:     rax, rcx, rdi, r8, flags.
    .type   .Lrotate, @function
.Lrotate:
    movl    %ecx, %edx
    cmpl    $16, %ecx
    je      .Lconvert
    cmpl    $4, %ecx
    jne     .Lbyte
    rorq    $16, %rdi
    jmp     .Lconvert
.Lbyte:
    rorq    $8, %rdi
.Lconvert:
    movq    %rdi, %rax
    movq    %rsi, %rdi
.Lnibble:
    rolq    $4, %rax
    movl    %eax, %r8d
    andl    $15, %r8d
    cmpl    $9, %r8d
    jbe     .Ldigit
    addb    $7, %r8b
.Ldigit:
    addb    $'0', %r8b
    movb    %r8b, (%rdi)
    incq    %rdi
    loop    .Lnibble
    ret
    .size   .Lrotate, .-.Lrotate
    .endif

    .section .note.GNU-stack,"",@progbits
