# Source: nasm-archive/examples/math/fibonacci/fibiterative.asm
# description: calculation of Fibonacci numbers iterative,results up to 128 bits long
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
.global _start

.section .bss
__base.bss:
buffer:
    .zero 1*(39)
buffer.end:
.equ buffer.length, .-buffer

.section .rodata
__base.rodata:
sTitle:
    .ascii "Fibonacci numbers (iteration) - by Agguro - 2013"
    .byte 10
.equ sTitle.length, .-sTitle
sSeparator:
    .ascii " : "
.equ sSeparator.length, .-sSeparator
sEOL:
    .byte 10
.equ sEOL.length, .-sEOL
sPeriod:
    .ascii "."
.equ sPeriod.length, .-sPeriod
sSec:
    .ascii "s"
    .byte 10
.equ sSec.length, .-sSec
sCount:
    .ascii "Number of calculations: "
.equ sCount.length, .-sCount
sExecTime:
    .ascii "Execution time : "
.equ sExecTime.length, .-sExecTime

.section .data
__base.data:
starttime:
__macro16_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro16_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro16_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro16_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro16_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro16_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro16_strucstart))
.endif
endtime:
__macro22_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro22_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro22_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro22_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro22_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro22_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro22_strucstart))
.endif

.section .text
_start:
    mov rsi, OFFSET FLAT:sTitle
    mov rdx, OFFSET FLAT:sTitle.length
    call Write
    xor r9,r9
    xor r8,r8
    call GetTime
    mov qword ptr [starttime+STRUC_TIMESPEC.tv_sec],rdx
    mov qword ptr [starttime+STRUC_TIMESPEC.tv_nsec],rax
    xor rdx,rdx
    xor rax,rax
    call WriteNumber
    call WriteSeparator
    xor rdx,rdx
    xor rax,rax
    call WriteNumber
    call WriteEOL
    inc rax
    call WriteNumber
    call WriteSeparator
    call WriteNumber
    call WriteEOL
    mov rcx,2
_start.repeat:
    xchg rdx,r9
    xchg rax,r8
    add rax,r8
    adc rdx,r9
    jc Exit
    push rax
    push rdx
    xor rdx,rdx
    mov rax,rcx
    call WriteNumber
    call WriteSeparator
    pop rdx
    pop rax
    inc rcx
    call WriteNumber
    call WriteEOL
    jmp _start.repeat
Exit:
    call GetTime
    mov qword ptr [endtime+STRUC_TIMESPEC.tv_sec],rdx
    mov qword ptr [endtime+STRUC_TIMESPEC.tv_nsec],rax
    mov rsi, OFFSET FLAT:sCount
    mov rdx, OFFSET FLAT:sCount.length
    call Write
    mov rax,rcx
    xor rdx,rdx
    call WriteNumber
    call WriteEOL
    mov rsi, OFFSET FLAT:sExecTime
    mov rdx, OFFSET FLAT:sExecTime.length
    call Write
    mov rax,qword ptr [endtime+STRUC_TIMESPEC.tv_nsec]
    sub rax,qword ptr [starttime+STRUC_TIMESPEC.tv_nsec]
    cmp rax,0
    jge Exit.calculate
    neg rax
    sub qword ptr [endtime+STRUC_TIMESPEC.tv_sec],1
Exit.calculate:
    push rax
    mov rax,qword ptr [endtime+STRUC_TIMESPEC.tv_sec]
    sub rax,qword ptr [starttime+STRUC_TIMESPEC.tv_sec]
    xor rdx,rdx
    call Bits128ToDecimal
    call Write
    mov rsi, OFFSET FLAT:sPeriod
    mov rdx,1
    call Write
    pop rax
    xor rdx,rdx
    call Bits128ToDecimal
    cmp rdx,9
    je Exit.noleadingzero
    mov rcx,9
    sub rcx,rdx
Exit.leadingzero:
    dec rsi
    inc rdx
    mov byte ptr [rsi],48
    loop Exit.leadingzero
Exit.noleadingzero:
    call Write
    mov rsi, OFFSET FLAT:sSec
    mov rdx, OFFSET FLAT:sSec.length
    call Write
    xor rdi, rdi
    mov eax, 60
    syscall
WriteNumber:
    push rdx
    push rax
    call Bits128ToDecimal
    call Write
    pop rax
    pop rdx
    ret
WriteEOL:
    push rsi
    push rdx
    mov rsi, OFFSET FLAT:sEOL
    mov rdx, OFFSET FLAT:sEOL.length
    call Write
    pop rdx
    pop rsi
    ret
WriteSeparator:
    push rsi
    push rdx
    mov rsi, OFFSET FLAT:sSeparator
    mov rdx, OFFSET FLAT:sSeparator.length
    call Write
    pop rdx
    pop rsi
    ret
Bits128ToDecimal:
    push rax
    push rbx
    push rcx
    push rdi
    push r8
    push rbp
    mov rbp,rsp
    sub rsp,24
    mov r8,rax
    shl r8,32
    shr r8,32
    mov qword ptr [rsp],r8
    shr rax,32
    mov qword ptr [rsp+8],rax
    mov r8,rdx
    shl r8,32
    shr r8,32
    mov qword ptr [rsp+16],r8
    shr rdx,32
    mov qword ptr [rsp+24],rdx
    mov rdi, OFFSET FLAT:buffer.end-1
    xor rcx,rcx
Bits128ToDecimal.repeat:
    mov rbx,4
Bits128ToDecimal.checkNextDigit:
    dec rbx
    mov rax,qword ptr [rsp+rbx*8]
    cmp rax,0
    jnz Bits128ToDecimal.convert
    cmp rbx,0
    jne Bits128ToDecimal.checkNextDigit
    cmp rcx,0
    jne Bits128ToDecimal.adjustPointer
    mov byte ptr [rdi],48
    mov rcx,1
    jmp Bits128ToDecimal.exit
Bits128ToDecimal.convert:
    xor rdx,rdx
    push rbx
    mov rbx,10
    idiv rbx
    pop rbx
    mov qword ptr [rsp+rbx*8],rax
    cmp rbx,0
    je Bits128ToDecimal.isLastDigit
    shl rdx,32
    add qword ptr [rsp+rbx*8-8],rdx
    jmp Bits128ToDecimal.checkNextDigit
Bits128ToDecimal.isLastDigit:
    add dl,48
    mov byte ptr [rdi],dl
    dec rdi
    inc rcx
    jmp Bits128ToDecimal.repeat
Bits128ToDecimal.adjustPointer:
    inc rdi
Bits128ToDecimal.exit:
    mov rsi,rdi
    mov rdx,rcx
    mov rsp,rbp
    pop rbp
    pop r8
    pop rdi
    pop rcx
    pop rbx
    pop rax
    ret
Write:
    push rcx
    push rdi
    push rax
    mov edi, 1
    mov eax, 1
    syscall
    pop rax
    pop rdi
    pop rcx
    ret
GetTime:
    push rsi
    push rdi
    push rcx
    push rbp
    mov rbp,rsp
    sub rsp,16
    mov rsi, rsp
    xor rdi, rdi
    mov eax, 228
    syscall
    mov rdx,[rsp]
    mov rax,[rsp+8]
    mov rsp,rbp
    pop rbp
    pop rcx
    pop rdi
    pop rsi
    ret
