.syntax unified
.cpu cortex-m7
.thumb

/* int memory_range_valid(uint32_t address, uint32_t length)
 * r0=address, r1=length, result r0=0/1; clobbers r2-r3.
 * Only word-aligned, nonempty intervals fully contained in one region.
 * The subtraction form avoids address+length overflow.
 */
.section .text.memory_range_valid,"ax",%progbits
.global memory_range_valid
.type memory_range_valid,%function
.thumb_func
memory_range_valid:
    cbz     r1, 3f
    orr     r2, r0, r1
    tst     r2, #3
    bne     3f
    ldr     r2, =0x1ff00000
    ldr     r3, =0x1ff1e800
    cmp     r0, r2
    blo     1f
    cmp     r0, r3
    blo     2f
1:
    ldr     r2, =0x08000000
    ldr     r3, =0x08200000
    cmp     r0, r2
    blo     3f
    cmp     r0, r3
    bhs     3f
2:
    subs    r3, r3, r0
    cmp     r1, r3
    bhi     3f
    movs    r0, #1
    bx      lr
3:
    movs    r0, #0
    bx      lr
.size memory_range_valid, .-memory_range_valid
.ltorg

/* int memory_copy_words(uint32_t address, void *dest, uint32_t length)
 * r0=source, r1=aligned writable destination, r2=length
 * 0 means success, -1 means rejected. Destination is caller-owned.
 * No writes to the source, peripheral registers or option bytes.
 */
.section .text.memory_copy_words,"ax",%progbits
.global memory_copy_words
.type memory_copy_words,%function
.thumb_func
memory_copy_words:
    push    {r4-r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    tst     r5, #3
    bne     5f
    mov     r1, r6
    bl      memory_range_valid
    cbz     r0, 5f
4:
    ldr     r3, [r4], #4
    str     r3, [r5], #4
    subs    r6, r6, #4
    bne     4b
    movs    r0, #0
    pop     {r4-r6, pc}
5:
    movs    r0, #0
    mvns    r0, r0
    pop     {r4-r6, pc}
.size memory_copy_words, .-memory_copy_words
.ltorg
