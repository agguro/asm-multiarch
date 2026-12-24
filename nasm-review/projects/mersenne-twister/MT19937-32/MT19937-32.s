# Source: nasm-archive/projects/mersenne-twister/MT19937-32/MT19937-32.asm
# Description:  Mersenne twister algorithm to generate 32 bits unsigned integers.
.intel_syntax noprefix
.code64
.set __field, 0
.equ STRUC_TIMESPEC, __field
.equ STRUC_TIMESPEC.tv_sec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMESPEC.tv_nsec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMESPEC_size, (__field-STRUC_TIMESPEC)

.section .text
__base.text:
.set __field, 0
.equ STRUC_TIMEVAL, __field
.equ STRUC_TIMEVAL.tv_sec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEVAL.tv_usec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEVAL_size, (__field-STRUC_TIMEVAL)

.section .text
.set __field, 0
.equ STRUC_TIMEZONE, __field
.equ STRUC_TIMEZONE.tz_minuteswest, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEZONE.tz_dsttime, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEZONE_size, (__field-STRUC_TIMEZONE)

.section .text

.section .bss
__base.bss:
index:
index.start:
    .zero 1*(1*2)
index.end:
.equ index.length, index.end-index.start
MT:
MT.start:
    .zero 1*(624*4)
MT.end:
.equ MT.length, MT.end-MT.start
decimalbuffer:
decimalbuffer.start:
    .zero 1*(20*1)
decimalbuffer.end:
.equ decimalbuffer.length, decimalbuffer.end-decimalbuffer.start
testdata:
testdata.start:
    .zero 1*(1000000*4)
testdata.end:
.equ testdata.length, testdata.end-testdata.start

.section .data
__base.data:
sTitle:
sTitle.start:
    .ascii "Implementation of the 32 bits Mersenne Twister."
    .byte 10
    .ascii "by Agguro - 2013"
    .byte 10
sTitle.end:
.equ sTitle.length, sTitle.end-sTitle.start
sEOL:
sEOL.start:
    .byte 10
sEOL.end:
.equ sEOL.length, sEOL.end-sEOL.start
sSeparator:
sSeparator.start:
    .ascii ","
sSeparator.end:
.equ sSeparator.length, sSeparator.end-sSeparator.start
sSpace:
sSpace.start:
    .ascii " "
sSpace.end:
.equ sSpace.length, sSpace.end-sSpace.start
sPeriod:
sPeriod.start:
    .ascii "."
sPeriod.end:
.equ sPeriod.length, sPeriod.end-sPeriod.start
sSec:
sSec.start:
    .ascii "s"
sSec.end:
.equ sSec.length, sSec.end-sSec.start
sExecTime:
sExecTime.start:
    .ascii "Execution time to generate and store 1000000 integers: "
sExecTime.end:
.equ sExecTime.length, sExecTime.end-sExecTime.start
starttime:
__macro25_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro25_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro25_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro25_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro25_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro25_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro25_strucstart))
.endif
endtime:
__macro31_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro31_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro31_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro31_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro31_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro31_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro31_strucstart))
.endif

.section .text
.global _start
_start:
    mov rsi, OFFSET FLAT:sTitle
    mov rdx, OFFSET FLAT:sTitle.length
    call Write
    xor rdi, rdi
    call Initialize
    mov rcx, 1000000
    mov rdi, OFFSET FLAT:testdata
    call GetTime
    mov qword ptr [starttime+STRUC_TIMESPEC.tv_sec], rdx
    mov qword ptr [starttime+STRUC_TIMESPEC.tv_nsec], rax
_start.next:
    push rdi
    call ExtractNumber
    pop rdi
    stosd
    loop _start.next
    call GetTime
    mov qword ptr [endtime+STRUC_TIMESPEC.tv_sec], rdx
    mov qword ptr [endtime+STRUC_TIMESPEC.tv_nsec], rax
    mov rsi, OFFSET FLAT:testdata
    mov rcx, 1000000
_start.nextNumber:
    xor rax, rax
    lodsd
    push rsi
    call ConvertToDecimal
    push rcx
    push rsi
    push rdx
    mov rcx, rdx
    sub rcx, 12
    jz _start.noalignment
    neg rcx
_start.space:
    mov rsi, OFFSET FLAT:sSpace
    call WriteChar
    loop _start.space
_start.noalignment:
    pop rdx
    pop rsi
    pop rcx
    call Write
    mov rax, rcx
    dec rax
    mov rbx, 10
    xor rdx, rdx
    idiv rbx
    cmp rdx, 0
    jne _start.sameline
    mov rsi, OFFSET FLAT:sEOL
    jmp _start.printchar
_start.sameline:
    mov rsi, OFFSET FLAT:sSeparator
_start.printchar:
    call WriteChar
    pop rsi
    loop _start.nextNumber
    mov rsi, OFFSET FLAT:sEOL
    mov rdx, 1
    call Write
    mov rsi, OFFSET FLAT:sExecTime
    mov rdx, OFFSET FLAT:sExecTime.length
    call Write
    mov rax, qword ptr [endtime+STRUC_TIMESPEC.tv_nsec]
    sub rax, qword ptr [starttime+STRUC_TIMESPEC.tv_nsec]
    cmp rax, 0
    jge _start.calculate
    neg rax
    sub qword ptr [endtime+STRUC_TIMESPEC.tv_sec], 1
_start.calculate:
    push rax
    mov rax, qword ptr [endtime+STRUC_TIMESPEC.tv_sec]
    sub rax, qword ptr [starttime+STRUC_TIMESPEC.tv_sec]
    call ConvertToDecimal
    call Write
    mov rsi, OFFSET FLAT:sPeriod
    mov rdx, 1
    call Write
    pop rax
    call ConvertToDecimal
    cmp rdx, 9
    je _start.noleadingzero
    mov rcx, 9
    sub rcx, rdx
_start.leadingzero:
    dec rsi
    inc rdx
    mov byte ptr [rsi],48
    loop _start.leadingzero
_start.noleadingzero:
    call Write
    mov rsi, OFFSET FLAT:sSec
    mov rdx, 1
    call Write
_start.done:
    mov rsi, OFFSET FLAT:sEOL
    mov rdx, 1
    call Write
    xor rdi, rdi
    mov eax, 60
    syscall
Write:
    push rax
    push rcx
    push rdi
    mov edi, 1
    mov eax, 1
    syscall
    pop rdi
    pop rcx
    pop rax
    ret
WriteChar:
    push rdx
    mov rdx, 1
    call Write
    pop rdx
    ret
Initialize:
    push rax
    push rbx
    push rcx
    push rdx
    push rdi
    push rsi
    mov word ptr [index], 0
    cmp rdi, 0
    jne Initialize.start
    call GenerateSeed
Initialize.start:
    mov rdi, OFFSET FLAT:MT
    mov ecx, 1
    stosd
    mov rsi, rdi
    sub rsi, 4
Initialize.nexti:
    push rax
    shr eax, 30
    mov ebx, eax
    pop rax
    xor eax, ebx
    mov ebx, 0x6c078965
    xor rdx, rdx
    imul ebx
    add eax, ecx
    stosd
    inc ecx
    cmp ecx, 623
    jle Initialize.nexti
    call GenerateNumbers
    pop rsi
    pop rdi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret
GenerateNumbers:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    xor rcx, rcx
GenerateNumbers.repeat:
    mov rsi, OFFSET FLAT:MT
    mov ebx, ecx
    shl ebx, 2
    mov eax, dword ptr [rsi+rbx]
    and eax, 0x80000000
    push rax
    mov eax, ecx
    inc eax
    mov ebx, 624
    xor edx, edx
    idiv ebx
    mov ebx, edx
    shl ebx, 2
    mov eax, dword ptr [rsi+rbx]
    and eax, 0x7FFFFFFF
    pop rbx
    add eax, ebx
    push rax
    shr eax, 1
    push rax
    mov eax, ecx
    mov ebx, 397
    add eax, ebx
    mov ebx, 624
    xor rdx, rdx
    idiv ebx
    mov ebx, edx
    shl ebx, 2
    mov eax, dword ptr [rsi+rbx]
    pop rbx
    xor eax, ebx
    mov ebx, ecx
    shl ebx, 2
    and eax, 0x7FFFFFFF
    mov DWORD ptr [rsi+rbx], eax
    pop rax
    rcr eax, 1
    jnc GenerateNumbers.done
    mov eax, dword ptr [rsi+rbx]
    xor eax, 2567483615
    and eax, 0x7FFFFFFF
    mov DWORD ptr [rsi+rbx], eax
GenerateNumbers.done:
    inc rcx
    cmp ecx, 624
    jne GenerateNumbers.repeat
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret
ExtractNumber:
    push rbx
    push rcx
    push rdx
    push rsi
    xor rax, rax
    mov ax, word ptr [index]
    push rax
    inc eax
    mov ebx, 624
    xor rdx, rdx
    idiv ebx
    mov word ptr [index], dx
    pop rbx
    cmp ebx, 0
    jne ExtractNumber.getnumber
    push rbx
    call GenerateNumbers
    pop rbx
ExtractNumber.getnumber:
    mov rsi, OFFSET FLAT:MT
    shl rbx, 2
    mov eax,[rsi+rbx]
    mov edx, eax
    shr edx, 11
    xor eax, edx
    mov edx, eax
    shl edx, 7
    and edx, 2636928640
    xor eax, edx
    mov edx, eax
    shl edx, 15
    and edx, 4022730752
    xor eax, edx
    mov edx, eax
    shr edx, 18
    xor eax, edx
    and eax, 0x7FFFFFFF
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret
GenerateSeed:
    push rbp
    mov rbp, rsp
    sub rsp, 2*8
    mov rax, 228
    mov rsi, rsp
    xor rdi, rdi
    mov eax, 228
    syscall
    mov rax, [rsp]
    mov rbx, [rsp+8]
    imul rbx
    shl rax, 32
    shr rax, 32
    mov rsp, rbp
    pop rbp
    ret
ConvertToDecimal:
    pushfq
    mov rdi, OFFSET FLAT:decimalbuffer
    add rdi, 19
    mov rbx, 10
    std
ConvertToDecimal.repeat:
    xor rdx, rdx
    idiv rbx
    xchg rax, rdx
    or al, 0x30
    stosb
    xchg rax, rdx
    cmp rax, 0
    jne ConvertToDecimal.repeat
    inc rdi
    mov rsi, rdi
    mov rdx, OFFSET FLAT:decimalbuffer.end
    sub rdx, rdi
    popfq
    ret
GetTime:
    push rsi
    push rdi
    push rcx
    push rbp
    mov rbp, rsp
    sub rsp, 16
    mov rsi, rsp
    xor rdi, rdi
    mov eax, 228
    syscall
    mov rdx, [rsp]
    mov rax, [rsp+8]
    mov rsp, rbp
    pop rbp
    pop rcx
    pop rdi
    pop rsi
    ret
