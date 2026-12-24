.syntax unified
.cpu cortex-m7
.thumb

/* void boot_st_handoff(uint32_t initial_msp, uint32_t thumb_entry)
 * Never returns. Called in privileged Thread mode after hardware cleanup.
 * No stack access after replacing the MSP or selecting it in CONTROL.
 */
.section .text.boot_st_handoff,"ax",%progbits
.global boot_st_handoff
.type boot_st_handoff,%function
.thumb_func
boot_st_handoff:
    cpsid   i
    movs    r2, #0
    msr     msp, r0
    msr     control, r2
    isb
    msr     psp, r2
    msr     basepri, r2
    msr     faultmask, r2
    ldr     r2, =0xffffffff
    mov     lr, r2
    dsb
    isb
    cpsie   i
    bx      r1
.size boot_st_handoff, .-boot_st_handoff
.ltorg
