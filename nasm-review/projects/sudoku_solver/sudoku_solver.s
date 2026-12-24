# Source: nasm-archive/projects/sudoku_solver/sudoku_solver.asm
# Description:  A pure x86_64 assembly Sudoku solver using a recursive backtracking
.intel_syntax noprefix
.global _start
.equ sys_write, 1
.equ sys_exit, 60
.equ stdout, 1
.equ DIM, 9
.equ BLANK, 0

.section .data
__base.data:
msg_header:
    .ascii "********************************"
    .byte 10
    .ascii "        Sudoku Solver"
    .byte 10
    .ascii "********************************"
    .byte 10
    .byte 10
.equ msg_header_len, . - msg_header
msg_no_sol:
    .ascii "No solution exists for the given Sudoku"
    .byte 10
    .byte 10
.equ msg_no_sol_len, . - msg_no_sol
row_divider:
    .ascii "-------------------------------------"
    .byte 10
.equ row_divider_len, . - row_divider
pipe_char:
    .ascii "|"
space_char:
    .ascii " "
newline_char:
    .byte 10
grid:
    .long 0
    .long 9
    .long 0
    .long 0
    .long 0
    .long 0
    .long 8
    .long 5
    .long 3
    .long 0
    .long 0
    .long 0
    .long 8
    .long 0
    .long 0
    .long 0
    .long 0
    .long 4
    .long 0
    .long 0
    .long 8
    .long 2
    .long 0
    .long 3
    .long 0
    .long 6
    .long 9
    .long 5
    .long 7
    .long 4
    .long 0
    .long 0
    .long 2
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 0
    .long 9
    .long 0
    .long 0
    .long 6
    .long 4
    .long 7
    .long 9
    .long 4
    .long 0
    .long 1
    .long 0
    .long 8
    .long 5
    .long 0
    .long 0
    .long 7
    .long 0
    .long 0
    .long 0
    .long 0
    .long 6
    .long 0
    .long 0
    .long 0
    .long 6
    .long 8
    .long 2
    .long 0
    .long 0
    .long 0
    .long 0
    .long 9
    .long 0

.section .bss
__base.bss:
num_char_buf:
    .zero 1*(2)

.section .text
__base.text:
_start:
    mov rbp, rsp
    and rsp, -16
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:msg_header
    mov rdx, OFFSET FLAT:msg_header_len
    syscall
    mov rdi, OFFSET FLAT:grid
    call print_grid
    mov rdi, OFFSET FLAT:grid
    call solve_sudoku
    cmp rax, 1
    jne _start.no_solution
    mov rdi, OFFSET FLAT:grid
    call print_grid
    jmp _start.exit_success
_start.no_solution:
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:msg_no_sol
    mov rdx, OFFSET FLAT:msg_no_sol_len
    syscall
    mov rdi, 1
    jmp _start.exit
_start.exit_success:
    xor rdi, rdi
_start.exit:
    mov rax, OFFSET FLAT:sys_exit
    syscall
solve_sudoku:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call get_unassigned_location
    cmp rax, -1
    je solve_sudoku.solved_complete
    mov r12, rax
    mov r13, rdx
    mov r14, 1
solve_sudoku.backtrack_loop:
    cmp r14, 10
    jge solve_sudoku.fail_backtrack
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call is_safe
    cmp rax, 1
    jne solve_sudoku.next_digit
    mov rax, r12
    imul rax, 9
    add rax, r13
    mov dword ptr [rbx + rax * 4], r14d
    mov rdi, rbx
    call solve_sudoku
    cmp rax, 1
    je solve_sudoku.solved_complete
    mov rax, r12
    imul rax, 9
    add rax, r13
    mov dword ptr [rbx + rax * 4], OFFSET FLAT:BLANK
solve_sudoku.next_digit:
    inc r14
    jmp solve_sudoku.backtrack_loop
solve_sudoku.fail_backtrack:
    xor rax, rax
    jmp solve_sudoku.pop_cleanup
solve_sudoku.solved_complete:
    mov rax, 1
solve_sudoku.pop_cleanup:
    pop rbx
    pop r14
    pop r13
    pop r12
    pop rbp
    ret
is_safe:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push rbx
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r14
    call used_in_row
    cmp rax, 1
    je is_safe.unsafe_out
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    call used_in_col
    cmp rax, 1
    je is_safe.unsafe_out
    mov rax, r12
    xor rdx, rdx
    mov r8, 3
    div r8
    sub r12, rdx
    mov rax, r13
    xor rdx, rdx
    div r8
    sub r13, rdx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call used_in_box
    cmp rax, 1
    je is_safe.unsafe_out
    mov rax, 1
    jmp is_safe.safe_cleanup
is_safe.unsafe_out:
    xor rax, rax
is_safe.safe_cleanup:
    pop rbx
    pop r14
    pop r13
    pop r12
    pop rbp
    ret
used_in_row:
    xor ecx, ecx
used_in_row.loop:
    cmp ecx, OFFSET FLAT:DIM
    jge used_in_row.not_found
    mov rax, rsi
    imul rax, 9
    add rax, rcx
    cmp dword ptr [rdi + rax * 4], edx
    je used_in_row.found
    inc ecx
    jmp used_in_row.loop
used_in_row.found:
    mov rax, 1
    ret
used_in_row.not_found:
    xor rax, rax
    ret
used_in_col:
    xor ecx, ecx
used_in_col.loop:
    cmp ecx, OFFSET FLAT:DIM
    jge used_in_col.not_found
    mov rax, rcx
    imul rax, 9
    add rax, rsi
    cmp dword ptr [rdi + rax * 4], edx
    je used_in_col.found
    inc ecx
    jmp used_in_col.loop
used_in_col.found:
    mov rax, 1
    ret
used_in_col.not_found:
    xor rax, rax
    ret
used_in_box:
    xor r8d, r8d
used_in_box.row_loop:
    cmp r8d, 3
    jge used_in_box.not_found
    xor r9d, r9d
used_in_box.col_loop:
    cmp r9d, 3
    jge used_in_box.next_row
    mov rax, rsi
    add rax, r8
    imul rax, 9
    add rax, rdx
    add rax, r9
    cmp dword ptr [rdi + rax * 4], ecx
    je used_in_box.found
    inc r9d
    jmp used_in_box.col_loop
used_in_box.next_row:
    inc r8d
    jmp used_in_box.row_loop
used_in_box.found:
    mov rax, 1
    ret
used_in_box.not_found:
    xor rax, rax
    ret
get_unassigned_location:
    xor rsi, rsi
get_unassigned_location.row_l:
    cmp rsi, OFFSET FLAT:DIM
    jge get_unassigned_location.full
    xor rdx, rdx
get_unassigned_location.col_l:
    cmp rdx, OFFSET FLAT:DIM
    jge get_unassigned_location.next_row
    mov rax, rsi
    imul rax, 9
    add rax, rdx
    cmp dword ptr [rdi + rax * 4], OFFSET FLAT:BLANK
    je get_unassigned_location.found
    inc rdx
    jmp get_unassigned_location.col_l
get_unassigned_location.next_row:
    inc rsi
    jmp get_unassigned_location.row_l
get_unassigned_location.found:
    mov rax, rsi
    ret
get_unassigned_location.full:
    mov rax, -1
    ret
print_grid:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push rbx
    mov rbx, rdi
    xor r12, r12
print_grid.row_loop:
    cmp r12, OFFSET FLAT:DIM
    jge print_grid.done
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:row_divider
    mov rdx, OFFSET FLAT:row_divider_len
    syscall
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:pipe_char
    mov rdx, 1
    syscall
    xor r13, r13
print_grid.col_loop:
    cmp r13, OFFSET FLAT:DIM
    jge print_grid.end_row
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:space_char
    mov rdx, 1
    syscall
    mov rax, r12
    imul rax, 9
    add rax, r13
    mov eax, [rbx + rax * 4]
    cmp eax, OFFSET FLAT:BLANK
    jne print_grid.print_digit
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:space_char
    mov rdx, 1
    syscall
    jmp print_grid.print_delimiter
print_grid.print_digit:
    add al, 48
    mov [num_char_buf], al
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:num_char_buf
    mov rdx, 1
    syscall
print_grid.print_delimiter:
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:space_char
    mov rdx, 1
    syscall
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:pipe_char
    mov rdx, 1
    syscall
    inc r13
    jmp print_grid.col_loop
print_grid.end_row:
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:newline_char
    mov rdx, 1
    syscall
    inc r12
    jmp print_grid.row_loop
print_grid.done:
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:row_divider
    mov rdx, OFFSET FLAT:row_divider_len
    syscall
    mov rax, OFFSET FLAT:sys_write
    mov rdi, OFFSET FLAT:stdout
    mov rsi, OFFSET FLAT:newline_char
    mov rdx, 1
    syscall
    pop rbx
    pop r13
    pop r12
    pop rbp
    ret
