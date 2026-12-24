# Source: nasm-archive/projects/quadraticequations/quadraticequations.asm
# Description:  Generates a quadratic equation from a given squareroot of D,x1 and x2, all integers.
.intel_syntax noprefix
.code64

.section .text
__base.text:
GreatestCommonDivisor:
    push rbx
    mov rax,rdi
    mov rbx,rsi
    and rax,rax
    jns GreatestCommonDivisor.uispositive
    neg rax
GreatestCommonDivisor.uispositive:
    and rbx,rbx
    jns GreatestCommonDivisor.vispositive
    neg rbx
GreatestCommonDivisor.vispositive:
    and rbx,rbx
    jz GreatestCommonDivisor.returnu
    and rax,rax
    jz GreatestCommonDivisor.returnv
    push rcx
    push rdx
    push r8
    push r9
    mov r8,rax
    mov r9,rbx
    xor rcx,rcx
    mov rdx,1
GreatestCommonDivisor.l1:
    mov rax,r8
    mov rbx,r9
    or rax,rbx
    and rax,rdx
    jnz GreatestCommonDivisor.l2
    shr r8,1
    shr r9,1
    inc rcx
    jmp GreatestCommonDivisor.l1
GreatestCommonDivisor.l2:
    mov rax,r8
    and rax,rdx
    jnz GreatestCommonDivisor.l3
    shr r8,1
    jmp GreatestCommonDivisor.l2
GreatestCommonDivisor.l3:
    mov rax,r9
    and rax,rdx
    jnz GreatestCommonDivisor.l4
    shr r9,1
    jmp GreatestCommonDivisor.l3
GreatestCommonDivisor.l4:
    mov rax,r8
    mov rbx,r9
    cmp rax,rbx
    jle GreatestCommonDivisor.l5
    xor rax,rbx
    xor rbx,rax
    xor rax,rbx
GreatestCommonDivisor.l5:
    sub rbx,rax
    mov r8,rax
    mov r9,rbx
    and rbx,rbx
    jnz GreatestCommonDivisor.l3
    mov rax,r8
    shl rax,cl
    pop r9
    pop r8
    pop rdx
    pop rcx
    pop rbx
    ret
GreatestCommonDivisor.returnv:
    mov rax,rbx
GreatestCommonDivisor.returnu:
    pop rbx
    ret
HexToDecAscii:
    push rbx
    push rsi
    push rdi
    push r8
    mov r8,rdi
    mov rdi,rsi
    xor rax,rax
    stosq
    stosq
    stosd
    mov rdi,rsi
    add rdi,19
    mov rax,r8
    and rax,rax
    jz HexToDecAscii.iszero
    mov rbx,10
HexToDecAscii.repeat:
    xor rdx,rdx
    div rbx
    or dl,0x30
    mov byte ptr [rdi],dl
    dec rdi
    and rax,rax
    jnz HexToDecAscii.repeat
    mov rdx,rsi
    add rdx,19
    sub rdx,rdi
    inc rdi
    jmp HexToDecAscii.exit
HexToDecAscii.iszero:
    or byte ptr [rdi],48
    inc rdx
HexToDecAscii.exit:
    mov rax,rdi
    pop r8
    pop rdi
    pop rsi
    pop rbx
    ret
.set __field, 0
.equ FRACTION_STRUC, __field
.equ FRACTION_STRUC.numerator, __field
.set __field, __field + 8*(1)
.equ FRACTION_STRUC.denominator, __field
.set __field, __field + 8*(1)
.equ FRACTION_STRUC.sign, __field
.set __field, __field + 1*(1)
.equ FRACTION_STRUC.Load, __field
.set __field, __field + 8*(1)
.equ FRACTION_STRUC.Simplify, __field
.set __field, __field + 8*(1)
.equ FRACTION_STRUC.Write, __field
.set __field, __field + 8*(1)
.equ FRACTION_STRUC_size, (__field-FRACTION_STRUC)

.section .text

.section .text
FractionLOAD:
    cmp rsi,0
    jne FractionLOAD.continue
    mov rdx, OFFSET FLAT:__at_fractionerror.length
    mov rsi, OFFSET FLAT:__at_fractionerror
    mov edi, 2
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
FractionLOAD.continue:
    push rax
    push rcx
    push rdi
    push rsi
    mov rcx,rax
    sub rcx, OFFSET FLAT:FRACTION_STRUC.Load - FRACTION_STRUC
    xor al,al
    inc al
    cmp rdi,0
    jge FractionLOAD.np
    neg rdi
    neg al
FractionLOAD.np:
    mov qword ptr [rcx+FRACTION_STRUC.numerator],rdi
    cmp rsi,0
    jge FractionLOAD.dp
    neg rsi
    neg al
FractionLOAD.dp:
    mov qword ptr [rcx+FRACTION_STRUC.denominator],rsi
    mov byte ptr [rcx+FRACTION_STRUC.sign],al
    pop rsi
    pop rdi
    pop rcx
    pop rax
FractionLOAD.done:
    ret
FractionSIMPLIFY:
    push rax
    push rbx
    push rcx
    push rdx
    mov rcx,rax
    sub rcx, OFFSET FLAT:FRACTION_STRUC.Simplify - FRACTION_STRUC
    mov rdi,qword ptr [rcx+FRACTION_STRUC.numerator]
    mov rsi,qword ptr [rcx+FRACTION_STRUC.denominator]
    call GreatestCommonDivisor
    and rax,rax
    jz FractionSIMPLIFY.done
    mov rbx,rax
    mov rax,rdi
    xor rdx,rdx
    idiv rbx
    mov qword ptr [rcx+FRACTION_STRUC.numerator],rax
    mov rax,rsi
    idiv rbx
    mov qword ptr [rcx+FRACTION_STRUC.denominator],rax
FractionSIMPLIFY.done:
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret
FractionWRITE:
    push rax
    push rcx
    push rdi
    push rsi
    push r8
    mov rcx,rax
    sub rcx, OFFSET FLAT:FRACTION_STRUC.Write - FRACTION_STRUC
    mov byte ptr [__at_fractionbuffer],43
    mov al,byte ptr [rcx+FRACTION_STRUC.sign]
    cmp al,1
    je FractionWRITE.printplussign
    mov byte ptr [__at_fractionbuffer],45
    jmp FractionWRITE.printsign
FractionWRITE.printplussign:
    and rdi,rdi
    jz FractionWRITE.numerator
FractionWRITE.printsign:
    push rcx
    mov edx, 1
    mov rsi, OFFSET FLAT:__at_fractionbuffer
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
FractionWRITE.numerator:
    mov rdi,qword ptr [rcx+FRACTION_STRUC.numerator]
    mov rsi, OFFSET FLAT:__at_fractionbuffer
    call HexToDecAscii
    push rcx
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
    mov byte ptr [__at_fractionbuffer],47
    mov edx, 1
    mov rsi, OFFSET FLAT:__at_fractionbuffer
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    mov rdi,qword ptr [rcx+FRACTION_STRUC.denominator]
    mov rsi, OFFSET FLAT:__at_fractionbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
FractionWRITE.done:
    pop r8
    pop rsi
    pop rdi
    pop rcx
    pop rax
    ret

.section .bss
__base.bss:
contentlength:
    .zero 8*(1)
envparams:
    .zero 8*(1)
signbuffer:
    .zero 1*(1)
integerbuffer:
    .zero 1*(20)

.section .data
__base.data:
request_method:
    .ascii "REQUEST_METHOD"
.equ request_method.len, .-request_method
content_length:
    .ascii "CONTENT_LENGTH"
.equ content_length.len, .-content_length
post:
    .ascii "POST"
.equ post.len, .-post
d:
    .ascii "d="
.equ d.len, .-d
d.start:
    .quad 0
d.size:
    .quad 0
d.value:
    .quad 0
d.ascii:
.if (20)
    .zero (20)
.endif
d.ascstart:
    .quad 0
d.asclen:
    .quad 0
x1:
    .ascii "x1="
.equ x1.len, .-x1
x1.start:
    .quad 0
x1.size:
    .quad 0
x1.value:
    .quad 0
x1.ascii:
.if (20)
    .zero (20)
.endif
x1.ascstart:
    .quad 0
x1.asclen:
    .quad 0
x2:
    .ascii "x2="
.equ x2.len, .-x2
x2.start:
    .quad 0
x2.size:
    .quad 0
x2.value:
    .quad 0
x2.ascii:
.if (20)
    .zero (20)
.endif
x2.ascstart:
    .quad 0
x2.asclen:
    .quad 0
ampersand:
    .ascii "&"
minus:
    .ascii "-"
.equ minus.len, .-minus
plus:
    .ascii "+"
.equ plus.len, .-plus
division:
    .ascii "/"
.equ division.len, .-division
xx:
    .ascii "x²"
.equ xx.len, .-xx
x:
    .ascii "x"
.equ x.len, .-x
equals:
    .ascii "=0"
.equ equals.len, .-equals
httpheader:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
.equ httpheader.len, .-httpheader
JSONObject:
JSONObject.part1:
    .ascii "{\"d\":\""
.equ JSONObject.part1.len, .-JSONObject.part1
JSONObject.part2:
    .ascii "\",\"x1\":\""
.equ JSONObject.part2.len, .-JSONObject.part2
JSONObject.part3:
    .ascii "\",\"x2\":\""
.equ JSONObject.part3.len, .-JSONObject.part3
JSONObject.part4:
    .ascii "\",\"equation\":\""
.equ JSONObject.part4.len, .-JSONObject.part4
JSONObject.part5:
    .ascii "\"}"
.equ JSONObject.part5.len, .-JSONObject.part5
htmleol:
    .ascii "<br><br>"
.equ htmleol.len, .-htmleol
middle:
    .ascii "\":\""
.equ middle.length, .-middle
separator:
    .ascii "\",\""
.equ separator.length, .-separator
bottom:
    .ascii "\"}"
.equ bottom.length, .-bottom

.section .data
__at_fractionerror:
    .ascii "error: denominator cannot be zero"
    .byte 10
.equ __at_fractionerror.length, .-__at_fractionerror
__at_fractionbuffer:
.if (20)
    .zero (20)
.endif

.section .data
a:
__macro16_strucstart:
.if ((FRACTION_STRUC.numerator-FRACTION_STRUC)-(.-__macro16_strucstart))
    .zero ((FRACTION_STRUC.numerator-FRACTION_STRUC)-(.-__macro16_strucstart))
.endif
    .quad 0
.if ((FRACTION_STRUC.denominator-FRACTION_STRUC)-(.-__macro16_strucstart))
    .zero ((FRACTION_STRUC.denominator-FRACTION_STRUC)-(.-__macro16_strucstart))
.endif
    .quad 0
.if ((FRACTION_STRUC.sign-FRACTION_STRUC)-(.-__macro16_strucstart))
    .zero ((FRACTION_STRUC.sign-FRACTION_STRUC)-(.-__macro16_strucstart))
.endif
    .byte 0
.if ((FRACTION_STRUC.Load-FRACTION_STRUC)-(.-__macro16_strucstart))
    .zero ((FRACTION_STRUC.Load-FRACTION_STRUC)-(.-__macro16_strucstart))
.endif
    .quad FractionLOAD
.if ((FRACTION_STRUC.Simplify-FRACTION_STRUC)-(.-__macro16_strucstart))
    .zero ((FRACTION_STRUC.Simplify-FRACTION_STRUC)-(.-__macro16_strucstart))
.endif
    .quad FractionSIMPLIFY
.if ((FRACTION_STRUC.Write-FRACTION_STRUC)-(.-__macro16_strucstart))
    .zero ((FRACTION_STRUC.Write-FRACTION_STRUC)-(.-__macro16_strucstart))
.endif
    .quad FractionWRITE
.if (FRACTION_STRUC_size-(.-__macro16_strucstart))
    .zero (FRACTION_STRUC_size-(.-__macro16_strucstart))
.endif

.section .data
b:
__macro26_strucstart:
.if ((FRACTION_STRUC.numerator-FRACTION_STRUC)-(.-__macro26_strucstart))
    .zero ((FRACTION_STRUC.numerator-FRACTION_STRUC)-(.-__macro26_strucstart))
.endif
    .quad 0
.if ((FRACTION_STRUC.denominator-FRACTION_STRUC)-(.-__macro26_strucstart))
    .zero ((FRACTION_STRUC.denominator-FRACTION_STRUC)-(.-__macro26_strucstart))
.endif
    .quad 0
.if ((FRACTION_STRUC.sign-FRACTION_STRUC)-(.-__macro26_strucstart))
    .zero ((FRACTION_STRUC.sign-FRACTION_STRUC)-(.-__macro26_strucstart))
.endif
    .byte 0
.if ((FRACTION_STRUC.Load-FRACTION_STRUC)-(.-__macro26_strucstart))
    .zero ((FRACTION_STRUC.Load-FRACTION_STRUC)-(.-__macro26_strucstart))
.endif
    .quad FractionLOAD
.if ((FRACTION_STRUC.Simplify-FRACTION_STRUC)-(.-__macro26_strucstart))
    .zero ((FRACTION_STRUC.Simplify-FRACTION_STRUC)-(.-__macro26_strucstart))
.endif
    .quad FractionSIMPLIFY
.if ((FRACTION_STRUC.Write-FRACTION_STRUC)-(.-__macro26_strucstart))
    .zero ((FRACTION_STRUC.Write-FRACTION_STRUC)-(.-__macro26_strucstart))
.endif
    .quad FractionWRITE
.if (FRACTION_STRUC_size-(.-__macro26_strucstart))
    .zero (FRACTION_STRUC_size-(.-__macro26_strucstart))
.endif

.section .data
c:
__macro36_strucstart:
.if ((FRACTION_STRUC.numerator-FRACTION_STRUC)-(.-__macro36_strucstart))
    .zero ((FRACTION_STRUC.numerator-FRACTION_STRUC)-(.-__macro36_strucstart))
.endif
    .quad 0
.if ((FRACTION_STRUC.denominator-FRACTION_STRUC)-(.-__macro36_strucstart))
    .zero ((FRACTION_STRUC.denominator-FRACTION_STRUC)-(.-__macro36_strucstart))
.endif
    .quad 0
.if ((FRACTION_STRUC.sign-FRACTION_STRUC)-(.-__macro36_strucstart))
    .zero ((FRACTION_STRUC.sign-FRACTION_STRUC)-(.-__macro36_strucstart))
.endif
    .byte 0
.if ((FRACTION_STRUC.Load-FRACTION_STRUC)-(.-__macro36_strucstart))
    .zero ((FRACTION_STRUC.Load-FRACTION_STRUC)-(.-__macro36_strucstart))
.endif
    .quad FractionLOAD
.if ((FRACTION_STRUC.Simplify-FRACTION_STRUC)-(.-__macro36_strucstart))
    .zero ((FRACTION_STRUC.Simplify-FRACTION_STRUC)-(.-__macro36_strucstart))
.endif
    .quad FractionSIMPLIFY
.if ((FRACTION_STRUC.Write-FRACTION_STRUC)-(.-__macro36_strucstart))
    .zero ((FRACTION_STRUC.Write-FRACTION_STRUC)-(.-__macro36_strucstart))
.endif
    .quad FractionWRITE
.if (FRACTION_STRUC_size-(.-__macro36_strucstart))
    .zero (FRACTION_STRUC_size-(.-__macro36_strucstart))
.endif
equation:
equation.xx:
    .ascii "x²"
.equ equation.xxlen, .-equation.xx
equation.x:
    .ascii "x"
.equ equation.xlen, .-equation.x
equation.zero:
    .ascii "=0"
.equ equation.zerolen, .-equation.zero
equation.astart:
    .ascii "a("
.equ equation.astartlen, .-equation.astart
equation.aend:
    .ascii ")=0 for any a in R"
.equ equation.aendlen, .-equation.aend
equation.basic:
    .ascii "ax²=0"
.equ equation.basiclen, .-equation.basic
rooterror:
rooterror.unequal:
    .ascii "if D=0, x1 and x2 cannot be the different."
.equ rooterror.unequallen, .-rooterror.unequal
rooterror.equal:
    .ascii "if D<>0, x1 and x2 cannot be the equal."
.equ rooterror.equallen, .-rooterror.equal
divsign:
    .ascii "/"
eol:
    .byte 10

.section .text
.global _start
_start:
    call CgiInit
    call IsPostBack
    and rax,rax
    jz _start.nopostback
    call GetContentLength
    mov r15,rax
    inc r15
    xor rdi, rdi
    mov eax, 12
    syscall
    mov r14,rax
    add rax,r15
    mov rdi, rax
    mov eax, 12
    syscall
    mov rdx, r15
    mov rsi, r14
    xor rdi, rdi
    mov eax, 0
    syscall
    add rax,r14
    mov byte ptr [rax],38
    mov rdi, OFFSET FLAT:d
    mov rsi, OFFSET FLAT:d.len
    mov rdx,r14
    mov rcx,r15
    call GetPostParam
    mov qword ptr [d.start],rax
    mov rdi,rax
    call GetPostValueLength
    mov qword ptr [d.size],rax
    mov rdi,qword ptr [d.start]
    mov rsi,rax
    call CheckParameter
    mov qword ptr [d.start],rax
    mov qword ptr [d.size],rdx
    mov rdi,qword ptr [d.start]
    mov rsi,qword ptr [d.size]
    call StringToInteger
    mov qword ptr [d.value],rax
    mov rdi,qword ptr [d.value]
    mov rsi, OFFSET FLAT:d.ascii
    call IntegerToString
    mov qword ptr [d.ascstart],rax
    mov qword ptr [d.asclen],rdx
    mov rdi, OFFSET FLAT:x1
    mov rsi, OFFSET FLAT:x1.len
    mov rdx,r14
    mov rcx,r15
    call GetPostParam
    mov qword ptr [x1.start],rax
    mov rdi,rax
    call GetPostValueLength
    mov qword ptr [x1.size],rax
    mov rdi,qword ptr [x1.start]
    mov rsi,rax
    call CheckParameter
    mov qword ptr [x1.start],rax
    mov qword ptr [x1.size],rdx
    mov rdi,qword ptr [x1.start]
    mov rsi,qword ptr [x1.size]
    call StringToInteger
    mov qword ptr [x1.value],rax
    mov rdi,qword ptr [x1.value]
    mov rsi, OFFSET FLAT:x1.ascii
    call IntegerToString
    mov qword ptr [x1.ascstart],rax
    mov qword ptr [x1.asclen],rdx
    mov rdi, OFFSET FLAT:x2
    mov rsi, OFFSET FLAT:x2.len
    mov rdx,r14
    mov rcx,r15
    call GetPostParam
    mov qword ptr [x2.start],rax
    mov rdi,rax
    call GetPostValueLength
    mov qword ptr [x2.size],rax
    mov rdi,qword ptr [x2.start]
    mov rsi,rax
    call CheckParameter
    mov qword ptr [x2.start],rax
    mov qword ptr [x2.size],rdx
    mov rdi,qword ptr [x2.start]
    mov rsi,qword ptr [x2.size]
    call StringToInteger
    mov qword ptr [x2.value],rax
    mov rdi,qword ptr [x2.value]
    mov rsi, OFFSET FLAT:x2.ascii
    call IntegerToString
    mov qword ptr [x2.ascstart],rax
    mov qword ptr [x2.asclen],rdx
    mov rdx, OFFSET FLAT:httpheader.len
    mov rsi, OFFSET FLAT:httpheader
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:JSONObject.part1.len
    mov rsi, OFFSET FLAT:JSONObject.part1
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, qword ptr [d.asclen]
    mov rsi, qword ptr [d.ascstart]
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:JSONObject.part2.len
    mov rsi, OFFSET FLAT:JSONObject.part2
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, qword ptr [x1.asclen]
    mov rsi, qword ptr [x1.ascstart]
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:JSONObject.part3.len
    mov rsi, OFFSET FLAT:JSONObject.part3
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, qword ptr [x2.asclen]
    mov rsi, qword ptr [x2.ascstart]
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:JSONObject.part4.len
    mov rsi, OFFSET FLAT:JSONObject.part4
    mov edi, 1
    mov eax, 1
    syscall
    call QuadraticEquation
_start.endjson:
    mov rdx, OFFSET FLAT:JSONObject.part5.len
    mov rsi, OFFSET FLAT:JSONObject.part5
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi, r14
    mov eax, 12
    syscall
_start.nopostback:
    xor rdi, rdi
    mov eax, 60
    syscall
CgiInit:
    push rbp
    add rsp,40
    mov rbp,rsp
    mov qword ptr [envparams],rbp
    sub rsp,40
    pop rbp
    ret
IsPostBack:
    push rdi
    push rsi
    push rdx
    mov rdi, OFFSET FLAT:request_method
    mov rsi,qword ptr [envparams]
    mov rdx, OFFSET FLAT:request_method.len
    call GetWebVar
    and rax,rax
    jz IsPostBack.done
    mov rsi,rax
    lodsd
    cmp eax,1414745936
    jne IsPostBack.done
    mov rax,1
IsPostBack.done:
    pop rdx
    pop rsi
    pop rdi
    ret
GetContentLength:
    push rdi
    push rsi
    push rdx
    mov rdi, OFFSET FLAT:content_length
    mov rsi,qword ptr [envparams]
    mov rdx, OFFSET FLAT:content_length.len
    call GetWebVar
    and rax,rax
    jz GetContentLength.done
    mov rsi,rax
    xor rcx,rcx
GetContentLength.nextdigit:
    xor rax,rax
    lodsb
    and al,al
    je GetContentLength.end
    xor rdx,rdx
    mov rbx,10
    imul rcx,rbx
    and al,0x0F
    add rcx,rax
    jmp GetContentLength.nextdigit
GetContentLength.end:
    mov rax,rcx
GetContentLength.done:
    pop rdx
    pop rsi
    pop rdi
    ret
GetWebVar:
    push r14
    push r15
    push rcx
    push rdx
    push rsi
    push rdi
    push rbp
    mov rbp,rsp
    mov r14,rdi
    mov r15,rdx
    mov rsp,rsi
    xor rdx,rdx
GetWebVar.search:
    pop rsi
    and rsi, rsi
    jz GetWebVar.done
    mov rcx,r15
    mov rdi,r14
    cld
    rep cmpsb
    jne GetWebVar.search
    inc rsi
GetWebVar.done:
    mov rax,rsi
    mov rsp,rbp
    pop rbp
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop r15
    pop r14
    ret
GetPostValueLength:
    push rdi
    push rcx
    xor rcx,rcx
    not rcx
    mov al,38
    repne scasb
    neg rcx
    dec rcx
    dec rcx
    mov rax,rcx
    pop rcx
    pop rdi
    ret
GetPostParam:
    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    xor rax,rax
    mov r8,rdi
    mov r9,rsi
    mov rsi,rdx
    add rdx,rcx
    cld
GetPostParam.search:
    cmp rsi,rdx
    ja GetPostParam.done
    mov rdi,r8
    mov rcx,r9
    rep cmpsb
    jne GetPostParam.search
    mov rax,rsi
GetPostParam.done:
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi
    ret
CheckParameter:
    push rsi
    push rdi
    push rcx
    mov rcx,rsi
    cmp rcx,0
    jz CheckParameter.done
    mov rsi,rdi
    lodsb
    dec rsi
    cmp al,45
    je CheckParameter.done
    cmp al,37
    jne CheckParameter.done
    cmp rcx,2
    jl CheckParameter.done
    lodsd
    and eax,0xFFFFFF
    sub rsi,4
    cmp eax,4338213
    je CheckParameter.ispositive
    jmp CheckParameter.done
CheckParameter.ispositive:
    inc rsi
    inc rsi
    inc rsi
    dec rcx
    dec rcx
    dec rcx
CheckParameter.done:
    mov rax,rsi
    mov rdx,rcx
    pop rcx
    pop rdi
    pop rsi
    ret
StringToInteger:
    push rbx
    push rcx
    push rdx
    push r8
    push r9
    push rdi
    push rsi
    mov rcx,rsi
    mov rsi,rdi
    xor r8,r8
    xor r9,r9
    xor rax,rax
    mov al,byte ptr [rsi]
    cmp al,45
    jne StringToInteger.checkdigits
    inc r8
    inc rsi
    dec rcx
    cmp rcx,0
    jz StringToInteger.done
StringToInteger.checkdigits:
    mov rax,r9
    xor rdx,rdx
    mov rbx,10
    mul rbx
    mov r9,rax
    xor rax,rax
    lodsb
    cmp al,48
    jl StringToInteger.done
    cmp al,57
    jg StringToInteger.done
    and al,0x0F
    add r9,rax
    loop StringToInteger.checkdigits
StringToInteger.done:
    mov rax,r9
    and r8,r8
    jz StringToInteger.exit
    neg rax
StringToInteger.exit:
    pop rsi
    pop rdi
    pop r9
    pop r8
    pop rdx
    pop rcx
    pop rbx
    ret
IntegerToString:
    push rdi
    push rsi
    push rbx
    push r8
    mov r8,rdi
    mov rdi,rsi
    xor rax,rax
    stosq
    stosq
    stosd
    mov rdi,rsi
    add rdi,19
    xor rdx,rdx
    mov rax,r8
    and rax,rax
    jz IntegerToString.iszero
    jns IntegerToString.convert
    neg rax
IntegerToString.convert:
    mov rbx,10
IntegerToString.repeat:
    xor rdx,rdx
    div rbx
    or dl,0x30
    mov byte ptr [rdi],dl
    dec rdi
    and rax,rax
    jnz IntegerToString.repeat
    and r8,r8
    jns IntegerToString.ispositive
    mov byte ptr [rdi],45
    dec rdi
IntegerToString.ispositive:
    mov rdx,rsi
    add rdx,19
    sub rdx,rdi
    inc rdi
    jmp IntegerToString.exit
IntegerToString.iszero:
    or byte ptr [rdi],48
    inc rdx
IntegerToString.exit:
    mov rax,rdi
    pop r8
    pop rbx
    pop rsi
    pop rdi
    ret
QuadraticEquation:
    mov rdi,1
    mov rsi,1
    mov rax, OFFSET FLAT:a+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rax, OFFSET FLAT:b+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rax, OFFSET FLAT:c+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rdi,qword ptr [d.value]
    cmp rdi,0
    je QuadraticEquation.discriminantiszero
    mov rdi,qword ptr [x1.value]
    sub rdi,qword ptr [x2.value]
    cmp rdi,0
    je QuadraticEquation.errorrootsequal
    mov rax,qword ptr [x1.value]
    sub rax,qword ptr [x2.value]
    mov r8,rax
    mov rdi,qword ptr [d.value]
    mov rsi,r8
    mov rax, OFFSET FLAT:a+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rax,qword ptr [x1.value]
    add rax,qword ptr [x2.value]
    mov rbx,qword ptr [d.value]
    xor rdx,rdx
    imul rbx
    neg rax
    mov rdi,rax
    mov rsi,r8
    mov rax, OFFSET FLAT:b+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rax,qword ptr [x1.value]
    mov rbx,qword ptr [x2.value]
    xor rdx,rdx
    imul rbx
    mov rbx,qword ptr [d.value]
    imul rbx
    mov rdi,rax
    mov rsi,r8
    mov rax, OFFSET FLAT:c+FRACTION_STRUC.Load
    call qword ptr [rax]
    call PrintEquation
    mov rdx, OFFSET FLAT:equation.zerolen
    mov rsi, OFFSET FLAT:equation.zero
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:htmleol.len
    mov rsi, OFFSET FLAT:htmleol
    mov edi, 1
    mov eax, 1
    syscall
    neg byte ptr [a+FRACTION_STRUC.sign]
    neg byte ptr [b+FRACTION_STRUC.sign]
    neg byte ptr [c+FRACTION_STRUC.sign]
    call PrintEquation
    mov rdx, OFFSET FLAT:equation.zerolen
    mov rsi, OFFSET FLAT:equation.zero
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:htmleol.len
    mov rsi, OFFSET FLAT:htmleol
    mov edi, 1
    mov eax, 1
    syscall
    ret
QuadraticEquation.discriminantiszero:
    mov rax,qword ptr [x1.value]
    sub rax,qword ptr [x2.value]
    cmp rax,0
    jne QuadraticEquation.errorrootsnotequal
    mov rax,qword ptr [x1.value]
    cmp rax,0
    je QuadraticEquation.basicequation
    mov rdi,1
    mov rsi,1
    mov rax, OFFSET FLAT:a+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rax,qword ptr [x1.value]
    sal rax,1
    neg rax
    mov rdi,rax
    mov rsi,1
    mov rax, OFFSET FLAT:b+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rax,qword ptr [x1.value]
    xor rdx,rdx
    imul rax
    mov rdi,rax
    mov rsi,1
    mov rax, OFFSET FLAT:c+FRACTION_STRUC.Load
    call qword ptr [rax]
    mov rdx, OFFSET FLAT:equation.astartlen
    mov rsi, OFFSET FLAT:equation.astart
    mov edi, 1
    mov eax, 1
    syscall
    call PrintEquation
    mov rdx, OFFSET FLAT:equation.aendlen
    mov rsi, OFFSET FLAT:equation.aend
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:htmleol.len
    mov rsi, OFFSET FLAT:htmleol
    mov edi, 1
    mov eax, 1
    syscall
    neg byte ptr [a+FRACTION_STRUC.sign]
    neg byte ptr [b+FRACTION_STRUC.sign]
    neg byte ptr [c+FRACTION_STRUC.sign]
    mov rdx, OFFSET FLAT:equation.astartlen
    mov rsi, OFFSET FLAT:equation.astart
    mov edi, 1
    mov eax, 1
    syscall
    call PrintEquation
    mov rdx, OFFSET FLAT:equation.aendlen
    mov rsi, OFFSET FLAT:equation.aend
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:htmleol.len
    mov rsi, OFFSET FLAT:htmleol
    mov edi, 1
    mov eax, 1
    syscall
    ret
QuadraticEquation.basicequation:
    mov rdx, OFFSET FLAT:equation.basiclen
    mov rsi, OFFSET FLAT:equation.basic
    mov edi, 1
    mov eax, 1
    syscall
    ret
QuadraticEquation.errorrootsequal:
    mov rdx, OFFSET FLAT:rooterror.equallen
    mov rsi, OFFSET FLAT:rooterror.equal
    mov edi, 1
    mov eax, 1
    syscall
    ret
QuadraticEquation.errorrootsnotequal:
    mov rdx, OFFSET FLAT:rooterror.unequallen
    mov rsi, OFFSET FLAT:rooterror.unequal
    mov edi, 1
    mov eax, 1
    syscall
    ret
PrintEquation:
    mov rax, OFFSET FLAT:a+FRACTION_STRUC.Simplify
    call qword ptr [rax]
    mov rax, OFFSET FLAT:b+FRACTION_STRUC.Simplify
    call qword ptr [rax]
    mov rax, OFFSET FLAT:c+FRACTION_STRUC.Simplify
    call qword ptr [rax]
    call PrintTermA
    call PrintTermB
    call PrintTermC
    ret
PrintTermA:
    mov rax,qword ptr [a+FRACTION_STRUC.numerator]
    cmp rax,0
    je PrintTermA.done
    mov cl,byte ptr [a+FRACTION_STRUC.sign]
    cmp cl,1
    je PrintTermA.nosign
    mov byte ptr [signbuffer],45
    mov edx, 1
    mov rsi, OFFSET FLAT:signbuffer
    mov edi, 1
    mov eax, 1
    syscall
PrintTermA.nosign:
    mov rax,qword ptr [a+FRACTION_STRUC.numerator]
    cmp rax,1
    je PrintTermA.nonumerator
    mov rdi,rax
    mov rsi, OFFSET FLAT:integerbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
PrintTermA.nonumerator:
    mov rdx, OFFSET FLAT:equation.xxlen
    mov rsi, OFFSET FLAT:equation.xx
    mov edi, 1
    mov eax, 1
    syscall
    mov rax,qword ptr [a+FRACTION_STRUC.denominator]
    cmp rax,1
    je PrintTermA.done
    mov byte ptr [signbuffer],47
    mov edx, 1
    mov rsi, OFFSET FLAT:signbuffer
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [a+FRACTION_STRUC.denominator]
    mov rsi, OFFSET FLAT:integerbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
PrintTermA.done:
    ret
PrintTermB:
    mov rax,qword ptr [b+FRACTION_STRUC.numerator]
    cmp rax,0
    je PrintTermB.done
    mov byte ptr [signbuffer],43
    mov cl,byte ptr [b+FRACTION_STRUC.sign]
    cmp cl,1
    je PrintTermB.printsign
    mov byte ptr [signbuffer],45
PrintTermB.printsign:
    mov edx, 1
    mov rsi, OFFSET FLAT:signbuffer
    mov edi, 1
    mov eax, 1
    syscall
    mov rax,qword ptr [b+FRACTION_STRUC.numerator]
    cmp rax,1
    je PrintTermB.nonumerator
    mov rdi,rax
    mov rsi, OFFSET FLAT:integerbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
PrintTermB.nonumerator:
    mov rdx, OFFSET FLAT:equation.xlen
    mov rsi, OFFSET FLAT:equation.x
    mov edi, 1
    mov eax, 1
    syscall
    mov rax,qword ptr [b+FRACTION_STRUC.denominator]
    cmp rax,1
    je PrintTermB.done
    mov byte ptr [signbuffer],47
    mov edx, 1
    mov rsi, OFFSET FLAT:signbuffer
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [b+FRACTION_STRUC.denominator]
    mov rsi, OFFSET FLAT:integerbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
PrintTermB.done:
    ret
PrintTermC:
    mov rax,qword ptr [c+FRACTION_STRUC.numerator]
    cmp rax,0
    je PrintTermC.done
    mov byte ptr [signbuffer],43
    mov cl,byte ptr [c+FRACTION_STRUC.sign]
    cmp cl,1
    je PrintTermC.printsign
    mov byte ptr [signbuffer],45
PrintTermC.printsign:
    mov edx, 1
    mov rsi, OFFSET FLAT:signbuffer
    mov edi, 1
    mov eax, 1
    syscall
    mov rax,qword ptr [c+FRACTION_STRUC.numerator]
    mov rdi,rax
    mov rsi, OFFSET FLAT:integerbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
    mov rax,qword ptr [c+FRACTION_STRUC.denominator]
    cmp rax,1
    je PrintTermC.done
    mov byte ptr [signbuffer],47
    mov edx, 1
    mov rsi, OFFSET FLAT:signbuffer
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [c+FRACTION_STRUC.denominator]
    mov rsi, OFFSET FLAT:integerbuffer
    call HexToDecAscii
    mov rsi, rax
    mov edi, 1
    mov eax, 1
    syscall
PrintTermC.done:
    ret
