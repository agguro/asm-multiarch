# Source: nasm-archive/examples/X11/x11hello.asm
# description: a x11 windows with some text.
.intel_syntax noprefix
.set __field, 0
.equ XDISPLAY, __field
.equ XDISPLAY.unknown1, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private1, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.fd, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.private2, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.proto_major_version, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.proto_minor_version, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.vendor, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private3, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private4, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private5, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private6, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.resource_alloc, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.byte_order, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.bitmap_unit, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.bitmap_pad, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.bitmap_bit_order, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.nformats, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.pixmap_format, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private8, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.release, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.private9, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private10, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.qlen, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.last_request_read, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.request, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private11, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private12, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private13, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private14, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.max_request_size, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.db, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private15, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.display_name, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.default_screen, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.nscreens, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.screens, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.motion_buffer, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private16, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.min_keycode, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.max_keycode, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.private17, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private18, __field
.set __field, __field + 8*(1)
.equ XDISPLAY.private19, __field
.set __field, __field + 4*(1)
.equ XDISPLAY.xdefaults, __field
.set __field, __field + 8*(1)
.equ XDISPLAY_size, (__field-XDISPLAY)

.section .text
__base.text:
.set __field, 0
.equ SCREEN, __field
.equ SCREEN.ext_data, __field
.set __field, __field + 8*(1)
.equ SCREEN.display, __field
.set __field, __field + 8*(1)
.equ SCREEN.root, __field
.set __field, __field + 8*(1)
.equ SCREEN.width, __field
.set __field, __field + 4*(1)
.equ SCREEN.height, __field
.set __field, __field + 4*(1)
.equ SCREEN.mwidth, __field
.set __field, __field + 4*(1)
.equ SCREEN.mheight, __field
.set __field, __field + 4*(1)
.equ SCREEN.ndepths, __field
.set __field, __field + 4*(1)
.equ SCREEN.depths, __field
.set __field, __field + 8*(1)
.equ SCREEN.root_depth, __field
.set __field, __field + 4*(1)
.equ SCREEN.root_visual, __field
.set __field, __field + 8*(1)
.equ SCREEN.default_gc, __field
.set __field, __field + 8*(1)
.equ SCREEN.cmap, __field
.set __field, __field + 8*(1)
.equ SCREEN.white_pixel, __field
.set __field, __field + 8*(1)
.equ SCREEN.black_pixel, __field
.set __field, __field + 8*(1)
.equ SCREEN.max_maps, __field
.set __field, __field + 4*(1)
.equ SCREEN.min_maps, __field
.set __field, __field + 4*(1)
.equ SCREEN.backing_store, __field
.set __field, __field + 4*(1)
.equ SCREEN.save_unders, __field
.set __field, __field + 4*(1)
.equ SCREEN.root_input_mask, __field
.set __field, __field + 4*(1)
.equ SCREEN_size, (__field-SCREEN)

.section .text
.extern XOpenDisplay
.extern XCreateSimpleWindow
.extern XSelectInput
.extern XMapWindow
.extern XNextEvent
.extern XFillRectangle
.extern XDrawString
.extern XCloseDisplay

.section .bss
__base.bss:
d:
    .zero 8*(1)
w:
    .zero 8*(1)
e:
    .zero 1*(192)
gc:
    .zero 8*(1)
rootwindow:
    .zero 8*(1)
blackpixel:
    .zero 8*(1)
whitepixel:
    .zero 8*(1)

.section .rodata
__base.rodata:
msg:
    .ascii "Hello, World!"
.equ msg.len, .-msg

.section .data
__base.data:
    s :
__macro18_strucstart:
.if ((SCREEN.ext_data-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.ext_data-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.display-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.display-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.root-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.root-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.width-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.width-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.height-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.height-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.mwidth-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.mwidth-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.mheight-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.mheight-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.ndepths-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.ndepths-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.depths-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.depths-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.root_depth-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.root_depth-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.root_visual-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.root_visual-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.default_gc-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.default_gc-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.cmap-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.cmap-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.white_pixel-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.white_pixel-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.black_pixel-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.black_pixel-SCREEN)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((SCREEN.max_maps-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.max_maps-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.min_maps-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.min_maps-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.backing_store-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.backing_store-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.save_unders-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.save_unders-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if ((SCREEN.root_input_mask-SCREEN)-(.-__macro18_strucstart))
    .zero ((SCREEN.root_input_mask-SCREEN)-(.-__macro18_strucstart))
.endif
    .long 0
.if (SCREEN_size-(.-__macro18_strucstart))
    .zero (SCREEN_size-(.-__macro18_strucstart))
.endif

.section .text
.global _start
_start:
    push rbp
    mov rbp,rsp
    sub rsp,8
    xor rdi,rdi
    call XOpenDisplay
    add rsp,8
    mov qword ptr [d],rax
    and rax,rax
    jz errordisplay
    mov [d],rax
    mov rax,qword ptr [d]
    mov eax,dword ptr [rax+0xe0]
    mov rax, OFFSET FLAT:d
    mov rax,[rax]
    add rax, OFFSET FLAT:XDISPLAY.default_screen-XDISPLAY
    mov eax,[rax]
    mov dword ptr [s],eax
    mov rax,qword ptr [d]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [s]
    shl rdx,0x7
    add rax,rdx
    mov rax,qword ptr [rax+0x10]
    mov qword ptr [rootwindow],rax
    mov rax,qword ptr [d]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [s]
    shl rdx,0x7
    add rax,rdx
    mov rax,qword ptr [rax+0x60]
    mov qword ptr [blackpixel],rax
    mov rax,qword ptr [d]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [s]
    shl rdx,0x7
    add rax,rdx
    mov rax,qword ptr [rax+0x58]
    mov qword ptr [whitepixel],rax
    mov rax,qword ptr [d]
    mov rax,qword ptr [rax+0xe8]
    mov edx,dword ptr [s]
    shl rdx,0x7
    add rax,rdx
    mov rax,qword ptr [rax+0x48]
    mov qword ptr [gc],rax
    push qword ptr [whitepixel]
    push qword ptr [blackpixel]
    push 1
    mov r9,100
    mov r8,100
    mov rcx,10
    mov rdx,10
    mov rsi,qword ptr [rootwindow]
    mov rdi,qword ptr [d]
    call XCreateSimpleWindow
    mov qword ptr [w],rax
    add rsp,0x18
    mov rdx,1 << 15|1 << 0
    mov rsi,qword ptr [w]
    mov rdi,qword ptr [d]
    call XSelectInput
    mov rsi,qword ptr [w]
    mov rdi,qword ptr [d]
    call XMapWindow
_start.repeat:
    sub rsp,8
    mov rsi, OFFSET FLAT:e
    mov rdi,qword ptr [d]
    call XNextEvent
    add rsp,8
    mov eax,[e]
    cmp eax,12
    jnz _start.nexttype
    sub rsp,8
    push 10
    mov r9d,10
    mov r8d,20
    mov ecx,20
    mov rdx,[gc]
    mov rsi,[w]
    mov rdi,[d]
    call XFillRectangle
    add rsp,16
    sub rsp,8
    push  OFFSET FLAT:msg.len
    mov r9, OFFSET FLAT:msg
    mov r8,50
    mov rcx,10
    mov rdx,[gc]
    mov rsi,qword ptr [w]
    mov rdi,[d]
    call XDrawString
    add rsp,16
    jmp _start.repeat
_start.nexttype:
    cmp eax,2
    je _start.break
    jmp _start.repeat
_start.break:
    mov rdi,qword ptr [d]
    call XCloseDisplay
errordisplay:
    xor rdi,rdi
    xor rdi, rdi
    mov eax, 60
    syscall
