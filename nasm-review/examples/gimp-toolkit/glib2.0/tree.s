# Source: nasm-archive/examples/gimp-toolkit/glib2.0/tree.asm
.intel_syntax noprefix
.code64
.extern g_tree_destroy
.extern g_tree_foreach
.extern g_tree_height
.extern g_tree_insert
.extern g_tree_lookup
.extern g_tree_new
.extern g_tree_nnodes
.extern g_print
.extern strcmp
.extern exit

.section .rodata
__base.rodata:
names:
names.fred:
    .ascii "Fred"
    .byte 0
names.mary:
    .ascii "Mary"
    .byte 0
names.sue:
    .ascii "Sue"
    .byte 0
names.john:
    .ascii "John"
    .byte 0
names.shelley:
    .ascii "Shelley"
    .byte 0
names.mark:
    .ascii "Mark"
    .byte 0
names.renato:
    .ascii "Renato"
    .byte 0
properties:
properties.loud:
    .ascii "Loud"
    .byte 0
properties.obnoxious:
    .ascii "Obnoxious"
    .byte 0
properties.drunk:
    .ascii "Drunk"
    .byte 0
properties.quiet:
    .ascii "Quiet"
    .byte 0
properties.civil:
    .ascii "Civil"
    .byte 0
properties.strange:
    .ascii "Strange"
    .byte 0
properties.mighty:
    .ascii "Mighty"
    .byte 0
messages:
messages.lookup:
    .ascii "Looking up %s => value %s"
    .byte 10
    .byte 0
messages.height:
    .ascii "Tree height: %d"
    .byte 10
    .byte 0
messages.nodes:
    .ascii "Tree nodes: %d"
    .byte 10
    .byte 0
messages.tree:
    .ascii "Tree:"
    .byte 10
    .byte 0
messages.node:
    .ascii "key: %s %s value: %s"
    .byte 10
    .byte 0
userdata:
    .ascii "=>"
    .byte 0

.section .bss
__base.bss:
tree:
    .zero 8*(1)
flag:
    .zero 1*(1)

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:compare
    call g_tree_new
    mov [tree],rax
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.fred
    mov rdx, OFFSET FLAT:properties.loud
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.mary
    mov rdx, OFFSET FLAT:properties.obnoxious
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.sue
    mov rdx, OFFSET FLAT:properties.drunk
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.john
    mov rdx, OFFSET FLAT:properties.quiet
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.shelley
    mov rdx, OFFSET FLAT:properties.civil
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.mark
    mov rdx, OFFSET FLAT:properties.strange
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.renato
    mov rdx, OFFSET FLAT:properties.mighty
    call g_tree_insert
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:names.fred
    call g_tree_lookup
    mov rdx,rax
    mov rdi, OFFSET FLAT:messages.lookup
    xor rax,rax
    call g_print
    mov rdi,[tree]
    call g_tree_height
    mov rsi,rax
    mov rdi, OFFSET FLAT:messages.height
    xor rax,rax
    call g_print
    mov rdi,[tree]
    call g_tree_nnodes
    mov rsi,rax
    mov rdi, OFFSET FLAT:messages.nodes
    xor rax,rax
    call g_print
    mov rdi, OFFSET FLAT:messages.tree
    xor rax,rax
    call g_print
    mov rdi,[tree]
    mov rsi, OFFSET FLAT:display
    mov rdx, OFFSET FLAT:userdata
    call g_tree_foreach
    mov rdi,[tree]
    call g_tree_destroy
    xor rdi,rdi
    mov [tree],rdi
    xor rdi,rdi
    call exit
display:
    push rbp
    mov rbp,rsp
    mov rcx,rsi
    mov rsi,rdi
    mov rdi, OFFSET FLAT:messages.node
    xor rax,rax
    call g_print
    xor rax,rax
    inc byte ptr [flag]
    cmp byte ptr [flag],4
    jl display.exit
    inc rax
display.exit:
    mov rsp,rbp
    pop rbp
    ret
compare:
    call strcmp
    ret
