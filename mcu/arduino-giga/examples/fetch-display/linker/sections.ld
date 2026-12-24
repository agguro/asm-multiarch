/* Identical section layout, linked separately with each core's MEMORY map. */
__stack_top = ORIGIN(RAM) + LENGTH(RAM);
__stack_size = 4096;
__stack_limit = __stack_top - __stack_size;

SECTIONS {
    .isr_vector ORIGIN(FLASH) : {
        KEEP(*(.isr_vector))
    } > FLASH
    .text : {
        *(.text .text.*)
        *(.rodata .rodata.*)
        . = ALIGN(4);
    } > FLASH
    .ARM.extab : { *(.ARM.extab*) } > FLASH
    .ARM.exidx : { *(.ARM.exidx*) } > FLASH
    .data : {
        . = ALIGN(4);
        __data_start = .;
        *(.data .data.*)
        . = ALIGN(4);
        __data_end = .;
    } > RAM AT> FLASH
    __data_load = LOADADDR(.data);
    .bss (NOLOAD) : {
        . = ALIGN(4);
        __bss_start = .;
        *(.bss .bss.*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > RAM
    .ARM.attributes 0 : { *(.ARM.attributes) }
    /DISCARD/ : { *(.note.GNU-stack) *(.comment) }
}
ASSERT(ADDR(.isr_vector) == ORIGIN(FLASH), "Invalid vector address")
ASSERT(SIZEOF(.isr_vector) >= 64, "Vector table missing")
ASSERT(__bss_end <= __stack_limit, "RAM overlaps reserved stack")
ASSERT((__stack_top & 7) == 0, "Stack must be 8-byte aligned")
