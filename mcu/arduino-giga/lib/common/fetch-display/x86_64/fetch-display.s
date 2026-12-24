# SPDX-License-Identifier: Apache-2.0
# Linux x86-64 GFB2 client; GNU as, Linux syscalls only.
.intel_syntax noprefix
.equ SYS_read, 0
.equ SYS_write, 1
.equ SYS_close, 3
.equ SYS_poll, 7
.equ SYS_ioctl, 16
.equ SYS_nanosleep, 35
.equ SYS_exit, 60
.equ SYS_clock_gettime, 228
.equ CLOCK_MONOTONIC, 1
.equ SYS_openat, 257
.equ AT_FDCWD, -100
.equ TCGETS, 0x5401
.equ TCSETS, 0x5402
.equ TCFLSH, 0x540b
.equ TIOCEXCL, 0x540c
.equ TIOCNXCL, 0x540d
.equ GFB2, 0x32424647
.equ CHUNK, 1024
.equ STAGE, 32768
.equ FRAME, 768000
.equ RGB_MAX, 1152000

.section .rodata
usage: .asciz "Usage:\n  fetch-display info PORT\n  fetch-display get PORT FILE [X Y W H]\n  fetch-display put PORT FILE [X Y W H]\n  fetch-display bench-get|bench-put PORT FILE [X Y W H]\n  fetch-display pack RGB888_FILE RGB565_FILE\n  fetch-display unpack RGB565_FILE RGB888_FILE\n"
err: .asciz "fetch-display: invalid input, I/O, protocol or checksum error\n"
pass: .asciz "PASS: "
fail: .asciz "FAIL: "
slash: .asciz "/"
different: .asciz " different pixels\n"
space: .asciz " "
fmt: .asciz " RGB565\n"
cmd_info: .asciz "info"
cmd_get: .asciz "get"
cmd_put: .asciz "put"
cmd_pack: .asciz "pack"
cmd_unpack: .asciz "unpack"
cmd_bench_get: .asciz "bench-get"
cmd_bench_put: .asciz "bench-put"
label_upload_ns: .asciz "upload_ns="
label_download_ns: .asciz "download_ns="
newline: .asciz "\n"

.section .bss
.balign 8
serial: .skip 4
serial_exclusive: .skip 4
mode: .skip 4
bench: .skip 4
.balign 8
phase_start: .skip 8
upload_ns: .skip 8
download_ns: .skip 8
file_path: .skip 8
argc: .skip 8
argv: .skip 8
width: .skip 4
height: .skip 4
pitch: .skip 4
rect: .skip 16
total: .skip 8
termios: .skip 64
header: .skip 24
request: .skip 17
wire: .skip 1028
status: .skip 1
.balign 8
input: .skip RGB_MAX+1
output: .skip RGB_MAX+1
number: .skip 32

.section .text
.global _start
_start:
    mov rax, [rsp]
    mov [argc], rax
    lea rax, [rsp+8]
    mov [argv], rax
    cmp qword ptr [argc], 2
    jb bad_usage
    mov rdi, [rax+8]
    lea rsi, [cmd_info]
    call equal
    test eax, eax
    jnz info_mode
    mov rax, [argv]
    mov rdi, [rax+8]
    lea rsi, [cmd_get]
    call equal
    test eax, eax
    jnz get_mode
    mov rax, [argv]
    mov rdi, [rax+8]
    lea rsi, [cmd_put]
    call equal
    test eax, eax
    jnz put_mode
    mov rax, [argv]
    mov rdi, [rax+8]
    lea rsi, [cmd_bench_get]
    call equal
    test eax, eax
    jnz bench_get_mode
    mov rax, [argv]
    mov rdi, [rax+8]
    lea rsi, [cmd_bench_put]
    call equal
    test eax, eax
    jnz bench_put_mode
    mov rax, [argv]
    mov rdi, [rax+8]
    lea rsi, [cmd_pack]
    call equal
    test eax, eax
    jnz pack_mode
    mov rax, [argv]
    mov rdi, [rax+8]
    lea rsi, [cmd_unpack]
    call equal
    test eax, eax
    jnz unpack_mode
    jmp bad_usage
info_mode:
    cmp qword ptr [argc], 3
    jne bad_usage
    mov dword ptr [mode], 0
    jmp serial_main
bench_get_mode:
    mov dword ptr [bench], 1
    jmp get_mode
bench_put_mode:
    mov dword ptr [bench], 1
    jmp put_mode
get_mode:
    mov dword ptr [mode], 1
    jmp transfer_args
put_mode:
    mov dword ptr [mode], 2
transfer_args:
    cmp qword ptr [argc], 4
    je transfer_file
    cmp qword ptr [argc], 8
    jne bad_usage
transfer_file:
    mov rax, [argv]
    mov rax, [rax+24]
    mov [file_path], rax
serial_main:
    mov rax, [argv]
    mov rdi, [rax+16]
    call open_serial
    call connect
    mov eax, [mode]
    test eax, eax
    jnz select_region
    mov edi, [width]
    call print_uint
    lea rdi, [space]
    call print
    mov edi, [height]
    call print_uint
    lea rdi, [space]
    call print
    mov edi, [pitch]
    call print_uint
    lea rdi, [fmt]
    call print
    jmp success
select_region:
    mov eax, [width]
    mov [rect+8], eax
    mov eax, [height]
    mov [rect+12], eax
    cmp qword ptr [argc], 8
    jne validate_region
    xor ebx, ebx
parse_loop:
    mov rax, [argv]
    mov rdi, [rax+32+rbx*8]
    call parse_uint
    mov [rect+rbx*4], eax
    inc ebx
    cmp ebx, 4
    jb parse_loop
validate_region:
    mov eax, [width]
    sub eax, [rect]
    jbe error
    cmp [rect+8], eax
    ja error
    mov eax, [height]
    sub eax, [rect+4]
    jbe error
    cmp [rect+12], eax
    ja error
    mov eax, [rect+8]
    imul eax, [rect+12]
    test eax, eax
    jz error
    add eax, eax
    mov [total], rax
    cmp dword ptr [mode], 1
    je download_file
    mov rdi, [file_path]
    lea rsi, [input]
    mov rdx, [total]
    call load_file
    cmp rax, [total]
    jne error
    call timed_upload
    call timed_download
    xor ebx, ebx
    xor ecx, ecx
    mov rdx, [total]
compare_loop:
    mov ax, [input+rcx]
    cmp ax, [output+rcx]
    je compare_next
    inc ebx
compare_next:
    add rcx, 2
    cmp rcx, rdx
    jb compare_loop
    lea rdi, [pass]
    test ebx, ebx
    jz report
    lea rdi, [fail]
report:
    call print
    mov edi, ebx
    call print_uint
    lea rdi, [slash]
    call print
    mov rdi, [total]
    shr rdi, 1
    call print_uint
    lea rdi, [different]
    call print
    call print_timings
    test ebx, ebx
    jnz mismatch
    jmp success
download_file:
    call timed_download
    mov rdi, [file_path]
    lea rsi, [output]
    mov rdx, [total]
    call save_file
    call print_timings
    jmp success

# CLOCK_MONOTONIC timestamp in nanoseconds.
# Bench modes time only protocol work, excluding file I/O, initial port
# configuration/handshake and comparison/printing.
monotonic_ns:
    sub rsp, 16
    mov edi, CLOCK_MONOTONIC
    mov rsi, rsp
    mov eax, SYS_clock_gettime
    syscall
    test rax, rax
    js error
    mov rax, [rsp]
    imul rax, rax, 1000000000
    add rax, [rsp+8]
    add rsp, 16
    ret

timed_upload:
    cmp dword ptr [bench], 0
    je upload
    call monotonic_ns
    mov [phase_start], rax
    call upload
    call monotonic_ns
    sub rax, [phase_start]
    mov [upload_ns], rax
    ret

timed_download:
    cmp dword ptr [bench], 0
    je download
    call monotonic_ns
    mov [phase_start], rax
    call download
    call monotonic_ns
    sub rax, [phase_start]
    mov [download_ns], rax
    ret

print_timings:
    cmp dword ptr [bench], 0
    je timings_done
    cmp dword ptr [mode], 2
    jne timing_download
    lea rdi, [label_upload_ns]
    call print
    mov rdi, [upload_ns]
    call print_uint
    lea rdi, [newline]
    call print
timing_download:
    lea rdi, [label_download_ns]
    call print
    mov rdi, [download_ns]
    call print_uint
    lea rdi, [newline]
    call print
timings_done:
    ret

# Open Linux tty in raw 115200 mode. Kernel x86-64 termios ABI (not libc).
open_serial:
    mov rsi, rdi
    mov edi, AT_FDCWD
    mov edx, 0x80902                # O_CLOEXEC | O_NONBLOCK | O_NOCTTY | O_RDWR
    mov eax, SYS_openat
    xor r10d, r10d
    syscall
    test rax, rax
    js error
    mov [serial], eax
    mov edi, eax
    mov esi, TIOCEXCL
    xor edx, edx
    mov eax, SYS_ioctl
    syscall
    test rax, rax
    js error
    mov dword ptr [serial_exclusive], 1
    mov edi, [serial]
    mov esi, TCGETS
    lea rdx, [termios]
    mov eax, SYS_ioctl
    syscall
    test rax, rax
    js error
    mov dword ptr [termios], 0
    mov dword ptr [termios+4], 0
    mov dword ptr [termios+8], 0x18b2 # B115200 | CLOCAL | CREAD | CS8
    mov dword ptr [termios+12], 0
    mov byte ptr [termios+22], 0     # VTIME
    mov byte ptr [termios+23], 1     # VMIN
    mov edi, [serial]
    mov esi, TCSETS
    lea rdx, [termios]
    mov eax, SYS_ioctl
    syscall
    test rax, rax
    js error
    sub rsp, 16
    mov qword ptr [rsp], 0
    mov qword ptr [rsp+8], 200000000
    mov rdi, rsp
    xor esi, esi
    mov eax, SYS_nanosleep
    syscall
    add rsp, 16
    mov edi, [serial]
    mov esi, TCFLSH
    xor edx, edx                   # TCIFLUSH
    mov eax, SYS_ioctl
    syscall
    test rax, rax
    js error
    ret

# Serial exact I/O. rsi buffer, rdx length, eax=0 read or 1 write.
# poll for at most 5 seconds of inactivity during each partial transfer.
serial_io:
    push r12
    push r13
    push r14
    mov r12, rsi
    mov r13, rdx
    mov r14d, eax
    sub rsp, 8
serial_loop:
    test r13, r13
    jz serial_done
    mov eax, [serial]
    mov [rsp], eax
    mov eax, 1
    test r14d, r14d
    jz poll_set
    mov eax, 4
poll_set:
    mov [rsp+4], eax
    mov rdi, rsp
    mov esi, 1
    mov edx, 5000
    mov eax, SYS_poll
    syscall
    cmp rax, -4
    je serial_loop
    test rax, rax
    jle error
    mov ax, [rsp+6]
    test ax, 0x38
    jnz error
    mov edi, [serial]
    mov rsi, r12
    mov rdx, r13
    mov eax, r14d
    syscall
    cmp rax, -4
    je serial_loop
    cmp rax, -11
    je serial_loop
    test rax, rax
    jle error
    add r12, rax
    sub r13, rax
    jmp serial_loop
serial_done:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    ret
send:
    mov eax, 1
    jmp serial_io
receive:
    xor eax, eax
    jmp serial_io
connect:
    mov byte ptr [request], 'S'
    lea rsi, [request]
    mov edx, 1
    call send
    lea rsi, [header]
    mov edx, 16
    call receive
    cmp dword ptr [header], GFB2
    jne error
    lea rsi, [header+16]
    mov edx, 8
    call receive
    cmp dword ptr [header+12], FRAME
    jne error
    cmp dword ptr [header+16], 1
    jne error
    mov eax, [header+4]
    mov edx, [header+8]
    cmp eax, 480
    jne check_landscape
    cmp edx, 800
    jne error
    jmp geometry_ok
check_landscape:
    cmp eax, 800
    jne error
    cmp edx, 480
    jne error
geometry_ok:
    lea ecx, [eax+eax]
    cmp ecx, [header+20]
    jne error
    mov [width], eax
    mov [height], edx
    mov [pitch], ecx
    ret

# FNV-1a, rsi=buffer, rdx=length -> eax.
hash:
    mov eax, 0x811c9dc5
    xor ecx, ecx
hash_loop:
    cmp rcx, rdx
    jae hash_done
    movzx r8d, byte ptr [rsi+rcx]
    xor eax, r8d
    imul eax, eax, 0x01000193
    inc rcx
    jmp hash_loop
hash_done:
    ret

# R request for entire selected rectangle; fetch packed blocks.
download:
    mov byte ptr [request], 'R'
    movdqu xmm0, [rect]
    movdqu [request+1], xmm0
    lea rsi, [request]
    mov edx, 17
    call send
    call receive_status
    xor r12d, r12d
download_loop:
    mov r13, [total]
    sub r13, r12
    jz download_done
    cmp r13, CHUNK
    jbe download_size
    mov r13d, CHUNK
download_size:
    mov byte ptr [request], 'N'
    lea rsi, [request]
    mov edx, 1
    call send
    lea rsi, [wire]
    lea rdx, [r13+4]
    call receive
    lea rsi, [wire]
    mov rdx, r13
    call hash
    cmp eax, [wire+r13]
    jne error
    lea rsi, [wire]
    lea rdi, [output+r12]
    mov rcx, r13
    rep movsb
    add r12, r13
    jmp download_loop
download_done:
    ret
receive_status:
    lea rsi, [status]
    mov edx, 1
    call receive
    cmp byte ptr [status], 0
    jne error
    ret

# W request in bounded packed row strips, at most STAGE bytes per transaction.
upload:
    xor r12d, r12d                 # first row relative to rect
    xor r13d, r13d                 # packed input offset
    mov ebx, [rect+8]
    add ebx, ebx                   # bytes per row
upload_strip:
    mov r14d, [rect+12]
    sub r14d, r12d
    jz upload_done
    mov eax, STAGE
    xor edx, edx
    div ebx
    cmp r14d, eax
    cmova r14d, eax
    mov byte ptr [request], 'W'
    mov eax, [rect]
    mov [request+1], eax
    mov eax, [rect+4]
    add eax, r12d
    mov [request+5], eax
    mov eax, [rect+8]
    mov [request+9], eax
    mov [request+13], r14d
    lea rsi, [request]
    mov edx, 17
    call send
    call receive_status
    mov ebp, r14d
    imul ebp, ebx
upload_block:
    mov r15d, ebp
    cmp r15d, CHUNK
    jbe upload_size
    mov r15d, CHUNK
upload_size:
    lea rsi, [input+r13]
    lea rdi, [wire]
    mov ecx, r15d
    rep movsb
    lea rsi, [wire]
    mov edx, r15d
    call hash
    mov [wire+r15], eax
    lea rsi, [wire]
    lea edx, [r15+4]
    call send
    call receive_status
    add r13, r15
    sub ebp, r15d
    jnz upload_block
    add r12d, r14d
    jmp upload_strip
upload_done:
    ret

# pack/unpack commands operate on raw packed RGB888 / little-endian RGB565.
pack_mode:
    mov dword ptr [mode], 3
    jmp converter
unpack_mode:
    mov dword ptr [mode], 4
converter:
    cmp qword ptr [argc], 4
    jne bad_usage
    mov rax, [argv]
    mov rdi, [rax+16]
    lea rsi, [input]
    mov edx, RGB_MAX
    call load_file
    mov r12, rax
    xor r13d, r13d
    xor r14d, r14d
    cmp dword ptr [mode], 3
    jne unpack_check
    xor edx, edx
    mov ecx, 3
    div rcx
    test rdx, rdx
    jnz error
pack_loop:
    cmp r13, r12
    jae convert_save
    movzx eax, byte ptr [input+r13]
    shr eax, 3
    shl eax, 11
    movzx edx, byte ptr [input+r13+1]
    shr edx, 2
    shl edx, 5
    or eax, edx
    movzx edx, byte ptr [input+r13+2]
    shr edx, 3
    or eax, edx
    mov [output+r14], ax
    add r13, 3
    add r14, 2
    jmp pack_loop
unpack_check:
    cmp r12, FRAME
    ja error
    test r12b, 1
    jnz error
unpack_loop:
    cmp r13, r12
    jae convert_save
    movzx eax, word ptr [input+r13]
    mov edx, eax
    shr edx, 11
    mov ecx, edx
    shl edx, 3
    shr ecx, 2
    or edx, ecx
    mov [output+r14], dl
    mov edx, eax
    shr edx, 5
    and edx, 63
    mov ecx, edx
    shl edx, 2
    shr ecx, 4
    or edx, ecx
    mov [output+r14+1], dl
    and eax, 31
    mov edx, eax
    shl eax, 3
    shr edx, 2
    or eax, edx
    mov [output+r14+2], al
    add r13, 2
    add r14, 3
    jmp unpack_loop
convert_save:
    mov rax, [argv]
    mov rdi, [rax+24]
    lea rsi, [output]
    mov rdx, r14
    call save_file
    jmp success

# Read a regular input up to limit and reject trailing bytes.
# rdi path, rsi buffer, rdx limit; returns size.
load_file:
    push r12
    push r13
    push r14
    push r15
    mov r12, rsi
    mov r13, rdx
    mov rsi, rdi
    mov edi, AT_FDCWD
    xor edx, edx
    mov eax, SYS_openat
    syscall
    test rax, rax
    js error
    mov r14d, eax
    xor r15d, r15d
load_loop:
    mov rdx, r13
    inc rdx
    sub rdx, r15
    jz error
    mov edi, r14d
    lea rsi, [r12+r15]
    xor eax, eax
    syscall
    cmp rax, -4
    je load_loop
    test rax, rax
    js error
    jz load_done
    add r15, rax
    cmp r15, r13
    ja error
    jmp load_loop
load_done:
    mov edi, r14d
    mov eax, SYS_close
    syscall
    mov rax, r15
    pop r15
    pop r14
    pop r13
    pop r12
    ret
# rdi path, rsi buffer, rdx length.
save_file:
    push r12
    push r13
    push r14
    mov r12, rsi
    mov r13, rdx
    mov rsi, rdi
    mov edi, AT_FDCWD
    mov edx, 0x241                 # O_WRONLY | O_CREAT | O_TRUNC
    mov r10d, 0x1a4               # 0644
    mov eax, SYS_openat
    syscall
    test rax, rax
    js error
    mov r14d, eax
save_loop:
    test r13, r13
    jz save_done
    mov edi, r14d
    mov rsi, r12
    mov rdx, r13
    mov eax, SYS_write
    syscall
    cmp rax, -4
    je save_loop
    test rax, rax
    jle error
    add r12, rax
    sub r13, rax
    jmp save_loop
save_done:
    mov edi, r14d
    mov eax, SYS_close
    syscall
    test rax, rax
    js error
    pop r14
    pop r13
    pop r12
    ret

equal:
    xor eax, eax
equal_loop:
    mov dl, [rdi]
    cmp dl, [rsi]
    jne equal_done
    test dl, dl
    jz equal_yes
    inc rdi
    inc rsi
    jmp equal_loop
equal_yes:
    mov eax, 1
equal_done:
    ret
parse_uint:
    xor eax, eax
    cmp byte ptr [rdi], 0
    je error
parse_loop_digit:
    movzx edx, byte ptr [rdi]
    test edx, edx
    jz parse_done
    sub edx, '0'
    cmp edx, 9
    ja error
    imul rax, rax, 10
    add rax, rdx
    mov ecx, 0xffffffff
    cmp rax, rcx
    ja error
    inc rdi
    jmp parse_loop_digit
parse_done:
    ret
print:
    mov rsi, rdi
    xor edx, edx
print_len:
    cmp byte ptr [rsi+rdx], 0
    je print_write
    inc rdx
    jmp print_len
print_write:
    mov edi, 1
    mov eax, SYS_write
    syscall
    ret
print_uint:
    mov rax, rdi
    lea rsi, [number+32]
    mov ecx, 10
decimal_loop:
    xor edx, edx
    div rcx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz decimal_loop
    lea rdx, [number+32]
    sub rdx, rsi
    jmp print_write
bad_usage:
    lea rdi, [usage]
    call print
    mov edi, 2
    jmp exit
error:
    lea rdi, [err]
    call print
    mov edi, 2
    jmp exit
mismatch:
    mov edi, 1
    jmp exit
success:
    xor edi, edi
exit:
    mov ebx, edi
    cmp dword ptr [serial_exclusive], 0
    je exit_now
    mov edi, [serial]
    mov esi, TIOCNXCL
    xor edx, edx
    mov eax, SYS_ioctl
    syscall
    mov edi, [serial]
    mov eax, SYS_close
    syscall
exit_now:
    mov edi, ebx
    mov eax, SYS_exit
    syscall
.section .note.GNU-stack,"",@progbits

