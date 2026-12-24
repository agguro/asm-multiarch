# Source: nasm-archive/projects/agguro/AboutBox/aboutbox.asm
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
.extern gtk_widget_add_events
.extern gtk_main
.extern gtk_main_quit
.extern g_signal_connect_data
.extern gdk_pixbuf_new_from_file
.extern gdk_pixbuf_loader_new
.extern gdk_pixbuf_loader_write
.extern gdk_pixbuf_loader_get_pixbuf
.extern gtk_image_new_from_pixbuf
.extern gtk_container_add
.extern gtk_container_set_border_width
.extern gtk_about_dialog_new
.extern gtk_about_dialog_set_comments
.extern gtk_about_dialog_set_copyright
.extern gtk_about_dialog_set_logo
.extern gtk_about_dialog_set_program_name
.extern gtk_about_dialog_set_version
.extern gtk_about_dialog_set_website
.extern gtk_dialog_run
.extern gtk_widget_destroy
.extern gtk_widget_hide
.extern gtk_window_set_transient_for

.section .rodata
__base.rodata:
logo:
    .incbin "pictures/logo.png"
.equ logo.size, .-logo
picture:
    .incbin "pictures/picture.png"
.equ picture.size, .-picture

.section .data
__base.data:
window:
window.handle:
    .quad 0
window.title:
    .ascii "click on the window"
    .byte 0
signal:
signal.destroy:
    .ascii "destroy"
    .byte 0
signal.buttonpressevent:
    .ascii "button-press-event"
    .byte 0
dialog:
dialog.handle:
    .quad 0
dialog.title:
    .ascii " this example"
    .byte 0
dialog.version:
    .ascii "1.0 - demo"
    .byte 0
dialog.copyright:
    .ascii "(c) Agguro - 2015"
    .byte 0
dialog.comments:
    .ascii "This is an example to create an about dialogbox"
    .byte 0
dialog.website:
    .ascii "https://github.com/agguro"
    .byte 0
loader:
    .quad 0
pixbuffer:
pixbuffer.icon:
    .quad 0
pixbuffer.image:
    .quad 0

.section .text
__base.text:
.global _start
_start:
    xor rsi, rsi
    xor rdi, rdi
    call gtk_init
    mov rdi,0
    call gtk_window_new
    mov qword ptr [window.handle], rax
    mov rdi, qword ptr [window.handle]
    mov rsi, 1
    call gtk_window_set_position
    mov rdi, qword ptr [window.handle]
    mov rsi, 220
    mov rdx, 150
    call gtk_window_set_default_size
    mov rdi, qword ptr [window.handle]
    mov rsi, OFFSET FLAT:window.title
    call gtk_window_set_title
    mov rdi, qword ptr [window.handle]
    mov rsi, 15
    call gtk_container_set_border_width
    mov rdi, qword ptr [window.handle]
    mov rsi, 256
    call gtk_widget_add_events
    call gdk_pixbuf_loader_new
    mov qword ptr [loader], rax
    mov rdi, qword ptr [loader]
    mov rsi, OFFSET FLAT:logo
    mov edx, OFFSET FLAT:logo.size
    xor rcx, rcx
    call gdk_pixbuf_loader_write
    mov rdi, qword ptr [loader]
    call gdk_pixbuf_loader_get_pixbuf
    mov qword ptr [pixbuffer.icon], rax
    mov rdi, qword ptr [window.handle]
    mov rsi, qword ptr [pixbuffer.icon]
    call gtk_window_set_icon
    xor r9d, r9d
    xor r8d, r8d
    mov rcx, qword ptr [window.handle]
    mov rdx, OFFSET FLAT:show_about
    mov rsi, OFFSET FLAT:signal.buttonpressevent
    mov rdi, qword ptr [window.handle]
    call g_signal_connect_data
    xor r9d, r9d
    xor r8d, r8d
    mov rcx, qword ptr [window.handle]
    mov rdx, OFFSET FLAT:gtk_main_quit
    mov rsi, OFFSET FLAT:signal.destroy
    mov rdi, qword ptr [window.handle]
    call g_signal_connect_data
    call gtk_about_dialog_new
    mov qword ptr [dialog.handle], rax
    mov rdi, qword ptr [dialog.handle]
    mov rsi, qword ptr [window.handle]
    call gtk_window_set_transient_for
    mov rdi, qword ptr [window.handle]
    call gtk_widget_show_all
    call gtk_main
Exit:
    xor rdi, rdi
    call exit
show_about:
    push rbp
    mov rbp, rsp
    call gdk_pixbuf_loader_new
    mov qword ptr [loader], rax
    mov rdi, qword ptr [loader]
    mov rsi, OFFSET FLAT:picture
    mov edx, OFFSET FLAT:picture.size
    xor rcx, rcx
    call gdk_pixbuf_loader_write
    mov rdi, qword ptr [loader]
    call gdk_pixbuf_loader_get_pixbuf
    mov qword ptr [pixbuffer.image], rax
    mov rdi, qword ptr [dialog]
    mov rsi, OFFSET FLAT:dialog.title
    call gtk_about_dialog_set_program_name
    mov rdi, qword ptr [dialog]
    mov rsi, OFFSET FLAT:dialog.version
    call gtk_about_dialog_set_version
    mov rdi, qword ptr [dialog]
    mov rsi, OFFSET FLAT:dialog.copyright
    call gtk_about_dialog_set_copyright
    mov rdi, qword ptr [dialog]
    mov rsi, OFFSET FLAT:dialog.comments
    call gtk_about_dialog_set_comments
    mov rdi, qword ptr [dialog]
    mov rsi, OFFSET FLAT:dialog.website
    call gtk_about_dialog_set_website
    mov rdi, qword ptr [dialog]
    mov rsi, qword ptr [pixbuffer.image]
    call gtk_about_dialog_set_logo
    mov rdi, qword ptr [dialog]
    mov rsi, qword ptr [pixbuffer.icon]
    call gtk_window_set_icon
    mov rdi, qword ptr [dialog]
    call gtk_dialog_run
    mov rdi, qword ptr [dialog]
    call gtk_widget_hide
    leave
    ret
