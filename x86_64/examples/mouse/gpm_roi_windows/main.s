# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Route motion and button events to four terminal regions.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../ansi.inc"
    .section .rodata
grid:
    .byte   1, 1, 12, 1, 1, 40, 12, 40  # Top and left, column-major order
entered:
    .ascii  "Entered              "
leaving:
    .ascii  "Leaving              "
pressed:
    .ascii  "Mouse button down    "
released:
    .ascii  "Mouse button up      "
left:
    .ascii  "Left Button clicked  "
middle:
    .ascii  "Middle Button clicked"
right:
    .ascii  "Right Button clicked "
blank:
    .fill   21, 1, 32

# r14 is the grid base. r12 and r13 are byte offsets, or 8 outside all boxes.
    .macro  origin index
    movzbl  (%r14,\index), %r8d
    movzbl  1(%r14,\index), %r9d
    .endm
    .macro  position index, row
    origin  \index
    addl    $\row, %r8d
    incl    %r9d
    cursor  %r8d, %r9d
    .endm
    .macro  message text
    leaq    \text(%rip), %rsi
    movl    $21, %ecx
    rep movsb
    .endm
    .macro  begin_ui
    leaq    grid(%rip), %r14
    leaq    frame(%rip), %rdi
    append  hide
    xorl    %r12d, %r12d
.Ldraw:
    origin  %r12
    box     38
    addl    $2, %r12d
    cmpl    $8, %r12d
    jb      .Ldraw
    flush_frame
    .endm
    .macro  on_event
    leaq    frame(%rip), %rdi
    xorl    %r13d, %r13d
.Lfind:
    origin  %r13
    movzwl  event+8(%rip), %eax
    subl    %r9d, %eax
    cmpl    $38, %eax                   # Unsigned bounds also exclude negative offsets.
    jae     .Lnext
    movzwl  event+10(%rip), %eax
    subl    %r8d, %eax
    cmpl    $10, %eax
    jb      .Lfound
.Lnext:
    addl    $2, %r13d
    cmpl    $8, %r13d
    jb      .Lfind
.Lfound:
    cmpl    %r12d, %r13d
    je      .Laction
    cmpl    $8, %r12d
    je      .Lenter
    position %r12, 1
    message leaving
.Lenter:
    movl    %r13d, %r12d
    cmpl    $8, %r12d
    je      .Lflush
    position %r12, 1
    message entered
.Laction:
    cmpl    $8, %r12d
    je      .Lflush
    testl   $down, event+12(%rip)
    jz      .Lrelease
    position %r12, 8
    message pressed
    jmp     .Lbuttons
.Lrelease:
    testl   $up, event+12(%rip)
    jz      .Lflush
    position %r12, 8
    message released
.Lbuttons:
    position %r12, 5
    testb   $4, event(%rip)
    jz      .Lmiddle
    message left
    jmp     .Lflush
.Lmiddle:
    testb   $2, event(%rip)
    jz      .Lright
    message middle
    jmp     .Lflush
.Lright:
    testb   $1, event(%rip)
    jz      .Lclear
    message right
    jmp     .Lflush
.Lclear:
    message blank
.Lflush:
    flush_frame
    .endm
    .include "../gpm.inc"
