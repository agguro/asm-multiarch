# Source: nasm-archive/examples/math/factorial/facrecursive.asm
# description: calculate factorial of n, result on STDOUT with recursion.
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
    .zero 1*(20)
buffer.end:
.equ buffer.length, .-buffer

.section .data
__base.data:
usage:
    .ascii "Recursive Factorial - by Agguro - 2013"
    .byte 10
    .ascii "Usage: facrecursive n"
    .byte 10
    .ascii "n must be an integer in [0..20]"
    .byte 10
.equ usage.length, .-usage
sResult:
    .ascii "!="
.equ sResult.length, .-sResult
sLf:
    .byte 10
.equ sLf.length, .-sLf
sExecution:
    .ascii "Execution time: "
.equ sExecution.length, .-sExecution
sPeriod:
    .ascii "."
.equ sPeriod.length, .-sPeriod
sSeconds:
    .ascii " secs"
.equ sSeconds.length, .-sSeconds
sZero:
    .ascii "0"
.equ sZero.length, .-sZero
starttime:
__macro15_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro15_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro15_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro15_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro15_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro15_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro15_strucstart))
.endif
endtime:
__macro21_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro21_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro21_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro21_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro21_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro21_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro21_strucstart))
.endif

.section .text
_start:
    pop rax
    cmp rax,2
    jne ShowUsage
    pop rax
    pop rsi
    call StringLength
    cmp rax,2
    jg ShowUsage
    call ParseInteger
    cmp rax,0
    jl ShowUsage
    cmp rax,20
    jg ShowUsage
    push rax
    push rax
    call GetTime
    mov qword ptr [starttime+STRUC_TIMESPEC.tv_sec], rdx
    mov qword ptr [starttime+STRUC_TIMESPEC.tv_nsec], rax
    pop rax
    call Factorial
    push rax
    call GetTime
    mov qword ptr [endtime+STRUC_TIMESPEC.tv_sec], rdx
    mov qword ptr [endtime+STRUC_TIMESPEC.tv_nsec], rax
    pop rax
    pop rbx
    xchg rbx,rax
    push rbx
    mov rsi, OFFSET FLAT:buffer.end-1
    xor rdx,rdx
    call Bits128ToDecimal
    mov rdx, OFFSET FLAT:buffer.end+1
    sub rdx,rsi
    call Write
    mov rsi, OFFSET FLAT:sResult
    mov rdx, OFFSET FLAT:sResult.length
    call Write
    pop rax
    mov rsi, OFFSET FLAT:buffer.end-1
    xor rdx,rdx
    call Bits128ToDecimal
    mov rdx, OFFSET FLAT:buffer.end+1
    sub rdx,rsi
    call Write
    mov rsi, OFFSET FLAT:sLf
    mov rdx,1
    call Write
    call WriteTime
    mov rsi, OFFSET FLAT:sLf
    mov rdx,1
    call Write
    jmp Exit
ShowUsage:
    mov rsi, OFFSET FLAT:usage
    mov rdx, OFFSET FLAT:usage.length
    call Write
Exit:
    xor rdi, rdi
    mov eax, 60
    syscall
Factorial:
    cmp rax,0
    jne Factorial.next
    mov rax,1
    push rax
    jmp Factorial.done
Factorial.next:
    push rax
    dec rax
    call Factorial
Factorial.done:
    pop rbx
    imul rbx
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
    mov rdi, OFFSET FLAT:buffer.end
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
    mov qword ptr [rsp+rbx*8], rax
    cmp rbx,0
    je Bits128ToDecimal.isLastDigit
    shl rdx,32
    add qword ptr [rsp+rbx*8-8],rdx
    jmp Bits128ToDecimal.checkNextDigit
Bits128ToDecimal.isLastDigit:
    add dl, 48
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
WriteTime:
    push rsi
    push rax
    push rcx
    push rdx
    mov rsi, OFFSET FLAT:sExecution
    mov rdx, OFFSET FLAT:sExecution.length
    call Write
    mov rax,qword ptr [endtime+STRUC_TIMESPEC.tv_nsec]
    mov rdx,qword ptr [endtime+STRUC_TIMESPEC.tv_sec]
    stc
    sub rax,qword ptr [starttime+STRUC_TIMESPEC.tv_nsec]
    sbb rdx,qword ptr [starttime+STRUC_TIMESPEC.tv_sec]
    cmp rax,0
    jge WriteTime.done
    add rax,1000000000
WriteTime.done:
    push rax
    mov rax,rdx
    xor rdx,rdx
    call Bits128ToDecimal
    call Write
    mov rsi, OFFSET FLAT:sPeriod
    mov rdx,1
    call Write
    pop rax
    xor rdx,rdx
    call Bits128ToDecimal
    push rdx
    push rsi
    mov rcx,rdx
WriteTime.leadingZero:
    cmp rcx, 9
    je WriteTime.writeNanos
    mov rsi, OFFSET FLAT:sZero
    mov rdx, OFFSET FLAT:sZero.length
    call Write
    inc rcx
    jmp WriteTime.leadingZero
    pop rdx
    call Write
WriteTime.writeNanos:
    pop rsi
    pop rdx
    call Write
    mov rsi, OFFSET FLAT:sSeconds
    mov rdx, OFFSET FLAT:sSeconds.length
    call Write
    pop rdx
    pop rcx
    pop rax
    pop rsi
    ret
Write:
    push rax
    push rdi
    push rcx
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    pop rdi
    pop rax
    ret
StringLength:
    push rcx
    push rsi
    xor rcx,rcx
StringLength.repeat:
    lodsb
    cmp al,0
    je StringLength.done
    inc rcx
    jmp StringLength.repeat
StringLength.done:
    mov rax,rcx
    pop rsi
    pop rcx
    ret
ParseInteger:
    push rsi
    push rbx
    push rcx
    mov rbx,10
    xor rcx,rcx
ParseInteger.repeat:
    lodsb
    cmp al,0
    je ParseInteger.done
    cmp al,48
    jb ParseInteger.error
    cmp al,57
    ja ParseInteger.error
    and al,0x0F
    xchg rcx,rax
    imul rbx
    xchg rcx,rax
    add rcx,rax
    jmp ParseInteger.repeat
ParseInteger.error:
    mov rax,-1
    jmp ParseInteger.exit
ParseInteger.done:
    mov rax,rcx
ParseInteger.exit:
    pop rcx
    pop rbx
    pop rsi
    ret
