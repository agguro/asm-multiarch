# Source: nasm-archive/examples/basics/uuid.asm
# description: Generates a UUID
.intel_syntax noprefix
.code64
.set __field, 0
.equ IOV_STRUC, __field
.equ IOV_STRUC.iov_base, __field
.set __field, __field + 8*(1)
.equ IOV_STRUC.iov_len, __field
.set __field, __field + 8*(1)
.equ IOV_STRUC_size, (__field-IOV_STRUC)

.section .text
__base.text:

.section .bss
__base.bss:
uuid:
uuid.group1:
    .zero 1*(8)
uuid.group2:
    .zero 1*(4)
uuid.group3:
    .zero 1*(4)
uuid.group4:
    .zero 1*(4)
uuid.group5:
    .zero 1*(12)

.section .data
__base.data:
iov:
s1:
__macro8_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro8_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro8_strucstart))
.endif
    .quad uuid.group1
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro8_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro8_strucstart))
.endif
    .quad 8
.if (IOV_STRUC_size-(.-__macro8_strucstart))
    .zero (IOV_STRUC_size-(.-__macro8_strucstart))
.endif
s2:
__macro14_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro14_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro14_strucstart))
.endif
    .quad hyphen
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro14_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 1
.if (IOV_STRUC_size-(.-__macro14_strucstart))
    .zero (IOV_STRUC_size-(.-__macro14_strucstart))
.endif
s3:
__macro20_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro20_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro20_strucstart))
.endif
    .quad uuid.group2
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro20_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro20_strucstart))
.endif
    .quad 4
.if (IOV_STRUC_size-(.-__macro20_strucstart))
    .zero (IOV_STRUC_size-(.-__macro20_strucstart))
.endif
s4:
__macro26_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro26_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro26_strucstart))
.endif
    .quad hyphen
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro26_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro26_strucstart))
.endif
    .quad 1
.if (IOV_STRUC_size-(.-__macro26_strucstart))
    .zero (IOV_STRUC_size-(.-__macro26_strucstart))
.endif
s5:
__macro32_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro32_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro32_strucstart))
.endif
    .quad uuid.group3
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro32_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro32_strucstart))
.endif
    .quad 4
.if (IOV_STRUC_size-(.-__macro32_strucstart))
    .zero (IOV_STRUC_size-(.-__macro32_strucstart))
.endif
s6:
__macro38_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro38_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro38_strucstart))
.endif
    .quad hyphen
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro38_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro38_strucstart))
.endif
    .quad 1
.if (IOV_STRUC_size-(.-__macro38_strucstart))
    .zero (IOV_STRUC_size-(.-__macro38_strucstart))
.endif
s7:
__macro44_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro44_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro44_strucstart))
.endif
    .quad uuid.group4
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro44_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro44_strucstart))
.endif
    .quad 4
.if (IOV_STRUC_size-(.-__macro44_strucstart))
    .zero (IOV_STRUC_size-(.-__macro44_strucstart))
.endif
s8:
__macro50_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro50_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro50_strucstart))
.endif
    .quad hyphen
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro50_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro50_strucstart))
.endif
    .quad 1
.if (IOV_STRUC_size-(.-__macro50_strucstart))
    .zero (IOV_STRUC_size-(.-__macro50_strucstart))
.endif
s9:
__macro56_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro56_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro56_strucstart))
.endif
    .quad uuid.group5
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro56_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro56_strucstart))
.endif
    .quad 12
.if (IOV_STRUC_size-(.-__macro56_strucstart))
    .zero (IOV_STRUC_size-(.-__macro56_strucstart))
.endif
s10:
__macro62_strucstart:
.if ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro62_strucstart))
    .zero ((IOV_STRUC.iov_base-IOV_STRUC)-(.-__macro62_strucstart))
.endif
    .quad crlf
.if ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro62_strucstart))
    .zero ((IOV_STRUC.iov_len-IOV_STRUC)-(.-__macro62_strucstart))
.endif
    .quad 1
.if (IOV_STRUC_size-(.-__macro62_strucstart))
    .zero (IOV_STRUC_size-(.-__macro62_strucstart))
.endif
crlf:
    .byte 10
hyphen:
    .ascii "-"

.section .text
.global _start
_start:
    mov rdi, OFFSET FLAT:uuid
    call generate
    mov rsi, OFFSET FLAT:uuid
    mov rdi, OFFSET FLAT:uuid
    mov rcx, 32
nextDigit:
    cld
    lodsb
    call nibbletoasciihex
    stosb
    loop nextDigit
    mov edx, 10
    mov rsi, OFFSET FLAT:iov
    mov edi, 1
    mov eax, 20
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
generate:
    mov rcx,32
generate.repeat:
    xor rax,rax
    mov rdx,0xF
    call GenerateRandom
    cld
    stosb
    loop generate.repeat
    ret
nibbletoasciihex:
    and al,0x0F
    or al,48
    cmp al,57
    jbe nibbletoasciihex.done
    add al,39
nibbletoasciihex.done:
    ret
GenerateRandom:
    mov rbx,0xF
    rdtsc
    push rax
    rdtsc
    mov rax,rdx
    pop rax
    rol rdx,32
    or rax,rdx
    call XorShift
    and rax,0xF
    ret
XorShift:
    mov rdx,rax
    shl rax,13
    xor rax,rdx
    mov rdx,rax
    shr rax,17
    xor rax,rdx
    mov rdx,rax
    shl rax,5
    xor rax,rdx
    ret
