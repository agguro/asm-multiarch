# Source: nasm-archive/libraries/source/c/pagesize.asm
# description: Get the pagesize programmatically of a platform in rax
.intel_syntax noprefix
.code64
.set __field, 0
.equ STAT_STRUC, __field
.equ STAT_STRUC.st_dev, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ino, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_nlink, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mod, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_uid, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_gid, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_rdev, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._pad1, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_size, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_blksize, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC._pad2, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_blocks, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_atime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_atime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mtime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mtime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ctime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ctime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused1, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused2, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused3, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC_size, (__field-STAT_STRUC)

.section .text
__base.text:
.set __field, 0
.equ FLOCK_STRUC, __field
.equ FLOCK_STRUC.l_type, __field
.set __field, __field + 2*(1)
.equ FLOCK_STRUC.l_whence, __field
.set __field, __field + 2*(1)
.equ FLOCK_STRUC.l_start, __field
.set __field, __field + 8*(1)
.equ FLOCK_STRUC.l_len, __field
.set __field, __field + 8*(1)
.equ FLOCK_STRUC.l_pid, __field
.set __field, __field + 4*(1)
.equ FLOCK_STRUC_size, (__field-FLOCK_STRUC)

.section .text
.set __field, 0
.equ F_OWNER_EX_STRUC, __field
.equ F_OWNER_EX_STRUC.type, __field
.set __field, __field + 8*(1)
.equ F_OWNER_EX_STRUC.pid, __field
.set __field, __field + 8*(1)
.equ F_OWNER_EX_STRUC_size, (__field-F_OWNER_EX_STRUC)

.section .text

.section .text
.global pagesize
pagesize:
    push r15
    push r14
    push r10
    push r9
    push r8
    push rdx
    push rsi
    push rdi
    xor r14,r14
    inc r14
    mov r15,r14
pagesize.repeat:
    shl r15,1
    xor r9, r9
    or r8, -1
    mov r10d, 0x20 | 0x02
    xor rdx, rdx
    mov rsi, r15
    xor rdi, rdi
    mov eax, 9
    syscall
    and rax,rax
    js pagesize.failed
    mov rdx,rax
    mov r15,rax
    add r15,r14
    mov rsi, r14
    mov rdi, r15
    mov eax, 11
    syscall
    mov r8,rax
    mov r15,r14
    shl r15,1
    mov rsi, r15
    mov rdi, rdx
    mov eax, 11
    syscall
    mov rax,r14
    and r8,r8
    jz pagesize.exit
    clc
    rcl r14,1
    jc pagesize.failed
    jmp pagesize.repeat
pagesize.failed:
    mov rax,-1
pagesize.exit:
    pop rdi
    pop rsi
    pop rdx
    pop r8
    pop r9
    pop r10
    pop r14
    pop r15
    ret
