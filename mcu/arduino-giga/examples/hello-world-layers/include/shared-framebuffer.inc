@ D2 SRAM: the first 32 bytes of the final 16 KiB are reserved
@ exclusively for the M7-to-M4 framebuffer descriptor.
.equ SHARED_FB_MAILBOX, 0x30044000
.equ SHARED_FB_MAGIC,   0x46423032
.equ SHARED_FB_SIZE,    32
.equ SHARED_FB_MAGIC_OFFSET,  0
.equ SHARED_FB_ADDR_OFFSET,   4
.equ SHARED_FB_PITCH_OFFSET,  8
.equ SHARED_FB_WIDTH_OFFSET,  12
.equ SHARED_FB_HEIGHT_OFFSET, 16
