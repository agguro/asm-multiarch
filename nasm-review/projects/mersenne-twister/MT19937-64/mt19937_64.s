# Source: nasm-archive/projects/mersenne-twister/MT19937-64/mt19937_64.asm
.intel_syntax noprefix
.code64
.global _start

.section .bss
__base.bss:
.balign 8
mt:
    .zero 8*(312)
mti:
    .zero 4*(1)
ascii_buf:
    .zero 1*(32)

.section .data
__base.data:
.balign 8
init_array:
    .quad 0x12345
    .quad 0x23456
    .quad 0x34567
    .quad 0x45678
init_len:
    .quad 4
txt_title:
    .ascii "1000 outputs of genrand64_int64()"
    .byte 10
.equ txt_title.len, .-txt_title
space:
    .ascii " "
newline:
    .byte 10

.section .text
__base.text:
_start:
    mov rdi, OFFSET FLAT:init_array
    mov rsi, [init_len]
    call init_by_array64
    mov rdi, 1
    mov rsi, OFFSET FLAT:txt_title
    mov rdx, OFFSET FLAT:txt_title.len
    mov rax, 1
    syscall
    xor r12, r12
_start.generation_loop:
    call genrand64_int64
    push rax
    call print_uint64
    mov rdi, 1
    mov rsi, OFFSET FLAT:space
    mov rdx, 1
    mov rax, 1
    syscall
    mov rax, r12
    xor rdx, rdx
    mov rcx, 5
    div rcx
    cmp rdx, 4
    jne _start.skip_newline
    mov rdi, 1
    mov rsi, OFFSET FLAT:newline
    mov rdx, 1
    mov rax, 1
    syscall
_start.skip_newline:
    pop rax
    inc r12
    cmp r12, 1000
    jl _start.generation_loop
    mov rdi, 1
    mov rsi, OFFSET FLAT:newline
    mov rdx, 1
    mov rax, 1
    syscall
    mov rdi, 0
    mov rax, 60
    syscall
init_genrand64:
    mov qword ptr [mt], rdi
    mov ecx, 1
    mov r8, 6364136223846793005
init_genrand64.init_loop:
    mov rax, qword ptr [mt + rcx*8 - 8]
    mov rdx, rax
    shr rdx, 62
    xor rax, rdx
    imul rax, r8
    add rax, rcx
    mov qword ptr [mt + rcx*8], rax
    inc rcx
    cmp rcx, 312
    jl init_genrand64.init_loop
    mov dword ptr [mti], 312
    ret
init_by_array64:
    push r12
    push r13
    push r14
    push r15
    mov r12, rdi
    mov r13, rsi
    mov rdi, 19650218
    call init_genrand64
    mov r14, 1
    xor r15, r15
    mov rcx, 312
    cmp rcx, r13
    cmovb rcx, r13
    mov r11, 3935559000370003845
init_by_array64.array_pass_1:
    push rcx
    mov rax, qword ptr [mt + r14*8 - 8]
    mov rdx, rax
    shr rdx, 62
    xor rax, rdx
    imul rax, r11
    xor rax, qword ptr [mt + r14*8]
    add rax, qword ptr [r12 + r15*8]
    add rax, r15
    mov qword ptr [mt + r14*8], rax
    inc r14
    inc r15
    cmp r14, 312
    jl init_by_array64.skip_i_reset_1
    mov rax, qword ptr [mt + 312*8 - 8]
    mov qword ptr [mt], rax
    mov r14, 1
init_by_array64.skip_i_reset_1:
    cmp r15, r13
    jl init_by_array64.skip_j_reset_1
    xor r15, r15
init_by_array64.skip_j_reset_1:
    pop rcx
    dec rcx
    jnz init_by_array64.array_pass_1
    mov rcx, 312 - 1
    mov r11, 2862933555777941757
init_by_array64.array_pass_2:
    push rcx
    mov rax, qword ptr [mt + r14*8 - 8]
    mov rdx, rax
    shr rdx, 62
    xor rax, rdx
    imul rax, r11
    xor rax, qword ptr [mt + r14*8]
    sub rax, r14
    mov qword ptr [mt + r14*8], rax
    inc r14
    cmp r14, 312
    jl init_by_array64.skip_i_reset_2
    mov rax, qword ptr [mt + 312*8 - 8]
    mov qword ptr [mt], rax
    mov r14, 1
init_by_array64.skip_i_reset_2:
    pop rcx
    dec rcx
    jnz init_by_array64.array_pass_2
    mov rax, 1
    shl rax, 63
    mov qword ptr [mt], rax
    pop r15
    pop r14
    pop r13
    pop r12
    ret
genrand64_int64:
    mov r8d, dword ptr [mti]
    cmp r8d, 312
    jae genrand64_int64.twist_required
genrand64_int64.extract_and_temper:
    mov r8d, r8d
    mov rax, qword ptr [mt + r8*8]
    inc r8d
    mov dword ptr [mti], r8d
    mov rdx, rax
    shr rdx, 29
    mov rcx, 0x5555555555555555
    and rdx, rcx
    xor rax, rdx
    mov rdx, rax
    shl rdx, 17
    mov rcx, 0x71D67FFFEDA60000
    and rdx, rcx
    xor rax, rdx
    mov rdx, rax
    shl rdx, 37
    mov rcx, 0xFFF7EEE000000000
    and rdx, rcx
    xor rax, rdx
    mov rdx, rax
    shr rdx, 43
    xor rax, rdx
    ret
genrand64_int64.twist_required:
    cmp r8d, 312 + 1
    jne genrand64_int64.run_twist_loop
    mov rdi, 5489
    call init_genrand64
genrand64_int64.run_twist_loop:
    xor ecx, ecx
    mov r9, 0xFFFFFFFF80000000
    mov r10, 0x000000007FFFFFFF
genrand64_int64.twist_block_1:
    mov rax, qword ptr [mt + rcx*8]
    and rax, r9
    mov rdx, qword ptr [mt + rcx*8 + 8]
    and rdx, r10
    or rax, rdx
    mov rdx, rax
    shr rdx, 1
    test rax, 1
    jz genrand64_int64.no_matrix_a_1
    push rax
    movabs rax, 0xB5026F5AA96619E9
    xor rdx, rax
    pop rax
genrand64_int64.no_matrix_a_1:
    xor rdx, qword ptr [mt + rcx*8 + 156*8]
    mov qword ptr [mt + rcx*8], rdx
    inc rcx
    cmp rcx, 312 - 156
    jl genrand64_int64.twist_block_1
genrand64_int64.twist_block_2:
    mov rax, qword ptr [mt + rcx*8]
    and rax, r9
    mov rdx, qword ptr [mt + rcx*8 + 8]
    and rdx, r10
    or rax, rdx
    mov rdx, rax
    shr rdx, 1
    test rax, 1
    jz genrand64_int64.no_matrix_a_2
    push rax
    movabs rax, 0xB5026F5AA96619E9
    xor rdx, rax
    pop rax
genrand64_int64.no_matrix_a_2:
    xor rdx, qword ptr [mt + rcx*8 + (156-312)*8]
    mov qword ptr [mt + rcx*8], rdx
    inc rcx
    cmp rcx, 312 - 1
    jl genrand64_int64.twist_block_2
    mov rax, qword ptr [mt + (312-1)*8]
    and rax, r9
    mov rdx, qword ptr [mt]
    and rdx, r10
    or rax, rdx
    mov rdx, rax
    shr rdx, 1
    test rax, 1
    jz genrand64_int64.no_matrix_a_final
    push rax
    movabs rax, 0xB5026F5AA96619E9
    xor rdx, rax
    pop rax
genrand64_int64.no_matrix_a_final:
    xor rdx, qword ptr [mt + (156-1)*8]
    mov qword ptr [mt + (312-1)*8], rdx
    mov dword ptr [mti], 0
    mov r8d, 0
    jmp genrand64_int64.extract_and_temper
print_uint64:
    lea rdi, [ascii_buf + 31]
    mov byte ptr [rdi], 0
    mov rcx, 10
    mov r11, 20
print_uint64.conversion_loop:
    xor rdx, rdx
    div rcx
    add dl, 48
    dec rdi
    mov [rdi], dl
    dec r11
    test rax, rax
    jnz print_uint64.conversion_loop
    test r11, r11
    jz print_uint64.flush_buffer
print_uint64.pad_loop:
    dec rdi
    mov byte ptr [rdi], 32
    dec r11
    jnz print_uint64.pad_loop
print_uint64.flush_buffer:
    lea rdx, [ascii_buf + 31]
    sub rdx, rdi
    mov rsi, rdi
    mov rdi, 1
    mov rax, 1
    syscall
    ret
