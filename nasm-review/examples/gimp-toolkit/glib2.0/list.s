# Source: nasm-archive/examples/gimp-toolkit/glib2.0/list.asm
.intel_syntax noprefix
.code64
.extern g_slist_append
.extern g_slist_free
.extern g_slist_insert
.extern g_slist_insert_sorted
.extern g_slist_prepend
.extern g_slist_reverse
.extern g_slist_sort
.extern g_slist_nth
.extern g_slist_find
.extern g_print
.extern strcmp
.extern exit

.section .rodata
__base.rodata:
names:
names.fred:
    .ascii "Fred"
    .byte 0
names.susie:
    .ascii "Susie"
    .byte 0
names.frank:
    .ascii "Frank"
    .byte 0
names.wilma:
    .ascii "Wilma"
    .byte 0
names.mary:
    .ascii "Mary"
    .byte 0
names.joe:
    .ascii "Joe"
    .byte 0
names.mike:
    .ascii "Mike"
    .byte 0
names.tyler:
    .ascii "Tyler"
    .byte 0
names.amy:
    .ascii "Amy"
    .byte 0
names.zoe:
    .ascii "Zoe"
    .byte 0
messages:
messages.original:
    .ascii "original list"
    .byte 10
    .ascii "-------------"
    .byte 10
    .byte 0
messages.reversinglist:
    .byte 10
    .ascii "reversing list"
    .byte 10
    .ascii "--------------"
    .byte 10
    .byte 0
messages.reversesorting:
    .byte 10
    .ascii "reverse sorted list"
    .byte 10
    .ascii "-------------------"
    .byte 10
    .byte 0
messages.sorting:
    .byte 10
    .ascii "sorted list"
    .byte 10
    .ascii "-----------"
    .byte 10
    .byte 0
messages.notfound:
    .ascii "not found."
    .byte 10
    .byte 0
messages.found:
    .ascii "found at %d."
    .byte 10
    .byte 0
messages.item:
    .ascii "%s "
messages.crlf:
    .byte 10
    .byte 0
messages.lookup:
    .ascii "looking up %s : "
    .byte 0

.section .bss
__base.bss:
list:
    .zero 8*(1)

.section .text
__base.text:
.global _start
_start:
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.fred
    call g_slist_append
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.susie
    call g_slist_append
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.frank
    call g_slist_append
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.wilma
    call g_slist_append
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.joe
    call g_slist_prepend
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.mary
    mov rdx,2
    call g_slist_insert
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.amy
    mov rdx, OFFSET FLAT:List.Sort
    call g_slist_insert_sorted
    mov [list],rax
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.zoe
    mov rdx, OFFSET FLAT:List.Sort
    call g_slist_insert_sorted
    mov [list],rax
    mov rdi, OFFSET FLAT:messages.original
    xor rax,rax
    call g_print
    mov rdi,[list]
    call List.Display
    mov rdi, OFFSET FLAT:messages.crlf
    xor rax,rax
    call g_print
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.mike
    call List.Lookup
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.mary
    call List.Lookup
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.fred
    call List.Lookup
    mov rdi,[list]
    mov rsi, OFFSET FLAT:names.tyler
    call List.Lookup
    mov rdi, OFFSET FLAT:messages.reversinglist
    call g_print
    mov rdi,[list]
    call g_slist_reverse
    mov [list],rax
    mov rdi,[list]
    call List.Display
    mov rdi, OFFSET FLAT:messages.sorting
    call g_print
    mov rdi,[list]
    mov rsi, OFFSET FLAT:List.Sort
    call g_slist_sort
    mov [list],rax
    mov rdi,[list]
    call List.Display
    mov rdi, OFFSET FLAT:messages.reversesorting
    call g_print
    mov rdi,[list]
    mov rsi, OFFSET FLAT:List.ReverseSort
    call g_slist_sort
    mov [list],rax
    mov rdi,[list]
    call List.Display
    mov rdi,[list]
    call g_slist_free
    xor rdi,rdi
    call exit
List:
List.Lookup:
    push rbp
    mov rbp,rsp
    push rdi
    push rsi
    mov rdi, OFFSET FLAT:messages.lookup
    xor rax,rax
    call g_print
    pop rsi
    pop rdi
    call g_slist_find
    mov rdi, OFFSET FLAT:messages.notfound
    and rax,rax
    jz List.print
    mov rsi,rax
    mov rdi, OFFSET FLAT:messages.found
    xor rax,rax
List.print:
    call g_print
    mov rsp,rbp
    pop rbp
    ret
List.Display:
    push rbp
    mov rbp,rsp
    sub rsp,0x0
    mov r15,rdi
    xor rsi,rsi
List.repeat:
    xor rax,rax
    mov rdi,r15
    call g_slist_nth
    and rax,rax
    jz List.done
    push rdi
    push rsi
    mov rsi,[rax]
    mov rdi, OFFSET FLAT:messages.item
    xor rax,rax
    call g_print
    pop rsi
    pop rdi
    inc esi
    jmp List.repeat
List.done:
    mov rsp,rbp
    pop rbp
    ret
List.ReverseSort:
    xor rdi,rsi
    xor rsi,rdi
    xor rdi,rsi
List.Sort:
    call strcmp
    ret
