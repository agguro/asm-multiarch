/* Capture mailbox: first 0x500 bytes of the reserved 16 KiB D2 region. */
ENTRY(reset_handler)
MEMORY {
    FLASH (rx)  : ORIGIN = 0x08100000, LENGTH = 1024K
    RAM   (rwx) : ORIGIN = 0x30044500, LENGTH = 0x3b00
}
INCLUDE linker/sections.ld
