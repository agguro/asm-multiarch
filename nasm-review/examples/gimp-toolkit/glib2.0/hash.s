# Source: nasm-archive/examples/gimp-toolkit/glib2.0/hash.asm
.intel_syntax noprefix
.code64
.extern g_hash_table_new
.extern g_hash_table_destroy
.extern g_hash_table_insert
.extern g_hash_table_foreach
.extern g_direct_hash
.extern g_direct_equal
.extern g_print
.extern exit

.section .rodata
__base.rodata:
prtKeyValue:
    .ascii "%d : %s %s %s"
    .byte 10
    .byte 0
testline1:
    .ascii "-----"
    .byte 10
    .byte 0
testline2:
    .ascii "compare %s - %s"
    .byte 10
    .byte 0
testline3:
    .ascii "create hash for %10s : %d"
    .byte 10
    .byte 0
userdata:
    .ascii "=>"
    .byte 0
keys:
keys.fred:
    .ascii "Fred"
    .byte 0
keys.mary:
    .ascii "Mary"
    .byte 0
keys.sue:
    .ascii "Sue"
    .byte 0
keys.john:
    .ascii "John"
    .byte 0
keys.shelley:
    .ascii "Shelley"
    .byte 0
keys.markus:
    .ascii "Markus"
    .byte 0
keys.renato:
    .ascii "Renato"
    .byte 0
values:
values.boring:
    .ascii "Boring"
    .byte 0
values.shifty:
    .ascii "Shifty"
    .byte 0
values.nice:
    .ascii "Nice"
    .byte 0
values.strange:
    .ascii "Strange"
    .byte 0
values.abnormal:
    .ascii "Abnormal"
    .byte 0
values.absentminded:
    .ascii "Absent minded"
    .byte 0
values.paranoid:
    .ascii "Paranoid"
    .byte 0
values.smart:
    .ascii "Smart"
    .byte 0
values.intelligent:
    .ascii "Intelligent"
    .byte 0
values.stubbytoes:
    .ascii "Stubby toes"
    .byte 0
datapairs:
    .quad keys.fred
    .quad values.boring
    .quad keys.mary
    .quad values.shifty
    .quad keys.sue
    .quad values.nice
    .quad keys.john
    .quad values.strange
    .quad keys.shelley
    .quad values.abnormal
    .quad keys.markus
    .quad values.absentminded
    .quad keys.renato
    .quad values.paranoid
    .quad keys.renato
    .quad values.smart
    .quad keys.renato
    .quad values.intelligent
    .quad keys.renato
    .quad values.stubbytoes
    .quad 0

.section .bss
__base.bss:
hTable:
    .zero 8*(1)

.section .text
__base.text:
.global _start
_start:
    mov rsi, OFFSET FLAT:g_direct_equal
    mov rdi, OFFSET FLAT:g_direct_hash
    call g_hash_table_new
    mov [hTable],rax
    mov r15,rax
    mov r14, OFFSET FLAT:datapairs
_start.repeat:
    mov rax,[r14]
    test rax,rax
    jz _start.endoflist
    mov rdx,[r14+8]
    mov rsi,[r14]
    mov rdi,r15
    call g_hash_table_insert
    add r14,16
    jmp _start.repeat
_start.endoflist:
    mov rdi,[hTable]
    mov rsi, OFFSET FLAT:fnPrintTable
    mov rdx, OFFSET FLAT:userdata
    call g_hash_table_foreach
    mov rdi,[hTable]
    call g_hash_table_destroy
    xor rdi,rdi
    call exit
fnPrintTable:
    push rbp
    mov rbp,rsp
    mov r8,rsi
    mov rcx,rdx
    mov rdx,rdi
    mov rsi,rdi
    mov rdi, OFFSET FLAT:prtKeyValue
    xor rax,rax
    call g_print
    mov rsp,rbp
    pop rbp
    ret
