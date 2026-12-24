# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Highlight a menu on motion and report clicks on row 23.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../ansi.inc"
    .section .rodata
choices:
    .ascii  "Choice 1Choice 2Choice 3Choice 4Exit"
lengths:
    .byte   8, 8, 8, 8, 4
reverse:
    .ascii  "\033[7m"
    .equ    reverse_len, .-reverse
reset:
    .ascii  "\033[0m"
    .equ    reset_len, .-reset
selection:
    .ascii  "Choice made is : "
    .equ    selection_len, .-selection
chosen:
    .ascii  " String Chosen is \""
    .equ    chosen_len, .-chosen

    .macro  label_text index
    leaq    choices(%rip), %rsi
    leaq    (%rsi,\index,8), %rsi
    leaq    lengths(%rip), %rcx
    movzbl  (%rcx,\index), %ecx
    rep movsb
    .endm

    .macro  begin_ui
    output  hide, hide_len
    xorl    %r12d, %r12d                # Initially highlight the first choice.
    jmp     .Ldraw
    .endm
    .macro  on_event
    movzwl  event+10(%rip), %r13d
    subl    $10, %r13d
    cmpl    $4, %r13d
    ja      .Lpoll
    movzwl  event+8(%rip), %eax
    subl    $27, %eax
    leaq    lengths(%rip), %rdx
    movzbl  (%rdx,%r13), %edx
    cmpl    %edx, %eax                  # Exclude the blank after each label.
    jae     .Lpoll
    testl   $1, event+12(%rip)
    jz      .Lclick
    cmpl    %r12d, %r13d
    je      .Lpoll
    movl    %r13d, %r12d
.Ldraw:
    leaq    frame(%rip), %rdi
    movl    $7, %r8d
    movl    $25, %r9d
    box     30
    xorl    %r13d, %r13d
.Litem:
    leal    10(%r13), %r8d
    cursor  %r8d, $27
    cmpl    %r12d, %r13d
    jne     .Lplain
    append  reverse
.Lplain:
    label_text %r13
    append  reset
    incl    %r13d
    cmpl    $5, %r13d
    jb      .Litem
    flush_frame
    jmp     .Lpoll
.Lclick:
    testl   $down, event+12(%rip)
    jz      .Lpoll
    cmpl    $4, %r13d
    je      .Lquit
    leaq    frame(%rip), %rdi
    cursor  $23, $1
    movl    $80, %ecx
    movb    $32, %al
    rep stosb
    cursor  $23, $1
    append  selection
    leal    1(%r13), %eax
    decimal
    append  chosen
    label_text %r13
    movw    $0x0a22, (%rdi)
    addq    $2, %rdi
    flush_frame
    .endm
    .include "../gpm.inc"
