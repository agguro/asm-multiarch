/* SRAM4 (D3), first 16 KiB; mailbox occupies first 0x500.
 * No Arduino RPC/OpenAMP in this example. */
ENTRY(reset_handler)
MEMORY {
    FLASH (rx)  : ORIGIN = 0x08100000, LENGTH = 1024K
    RAM   (rwx) : ORIGIN = 0x38000500, LENGTH = 0x3b00
}
INCLUDE ../m4-draw/linker/sections.ld
