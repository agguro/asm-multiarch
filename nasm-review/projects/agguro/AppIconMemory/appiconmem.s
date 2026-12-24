# Source: nasm-archive/projects/agguro/AppIconMemory/appiconmem.asm
.intel_syntax noprefix
.code64
.extern exit
.extern gtk_init
.extern gtk_window_new
.extern gtk_window_set_title
.extern gtk_window_set_default_size
.extern gtk_window_set_position
.extern gtk_window_set_icon
.extern gtk_widget_show_all
.extern gtk_main
.extern gtk_main_quit
.extern g_signal_connect_data
.extern gdk_pixbuf_new_from_file
.extern gdk_pixbuf_loader_new
.extern gdk_pixbuf_loader_write
.extern gdk_pixbuf_loader_get_pixbuf
.extern gtk_image_new_from_pixbuf
.extern gtk_container_add

.section .rodata
__base.rodata:
logo:
    .incbin "pictures/logo.png"
.equ logo.size, .-logo

.section .data
__base.data:
window:
window.handle:
    .quad 0
window.title:
    .ascii "agguro"
    .byte 0
signal:
signal.destroy:
    .ascii "destroy"
    .byte 0
loader:
    .quad 0
pixbuffer:
    .quad 0
image:
    .quad 0

.section .text
__base.text:
.global _start
_start:
    xor rsi, rsi
    xor rdi, rdi
    call gtk_init
    call gdk_pixbuf_loader_new
    mov qword ptr [loader], rax
    mov rdi, qword ptr [loader]
    mov rsi, OFFSET FLAT:logo
    mov edx, OFFSET FLAT:logo.size
    xor rcx, rcx
    call gdk_pixbuf_loader_write
    mov rdi, qword ptr [loader]
    call gdk_pixbuf_loader_get_pixbuf
    mov qword ptr [pixbuffer], rax
    mov rdi,0
    call gtk_window_new
    mov qword ptr [window.handle], rax
    mov rdi, qword ptr [pixbuffer]
    call gtk_image_new_from_pixbuf
    mov qword ptr [image], rax
    mov rdi, qword ptr [window.handle]
    mov rsi, qword ptr [image]
    call gtk_container_add
    mov rdi, qword ptr [window.handle]
    mov rsi, OFFSET FLAT:window.title
    call gtk_window_set_title
    mov rdi, qword ptr [window.handle]
    mov rsi, 230
    mov rdx, 150
    call gtk_window_set_default_size
    mov rdi, qword ptr [window.handle]
    mov rsi, 1
    call gtk_window_set_position
    mov rdi, qword ptr [window.handle]
    mov rsi, qword ptr [pixbuffer]
    call gtk_window_set_icon
    xor r9d, r9d
    xor r8d, r8d
    mov rcx, qword ptr [window.handle]
    mov rdx, OFFSET FLAT:gtk_main_quit
    mov rsi, OFFSET FLAT:signal.destroy
    mov rdi, qword ptr [window.handle]
    call g_signal_connect_data
    mov rdi, qword ptr [window.handle]
    call gtk_widget_show_all
    call gtk_main
Exit:
    xor rdi, rdi
    call exit
