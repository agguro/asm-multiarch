@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ Static RGB565 capture mailbox. Every owner has its own cache line.
@ M7: descriptor and request. M4: response and payload.
@ ============================================================
.equ CAP_MAILBOX,       0x30044000
.equ CAP_MAGIC,         0x31424647         @ "GFB1", little endian
.equ CAP_FB,            4
.equ CAP_WIDTH,         8
.equ CAP_HEIGHT,       12
.equ CAP_BYTES,        16
.equ CAP_REQUEST,      32
.equ CAP_OFFSET,       36
.equ CAP_RESPONSE,     64
.equ CAP_STATUS,       68
.equ CAP_PAYLOAD,      96
.equ CAP_CHUNK,      1024
.equ CAP_FRAME,    768000
.equ CAP_WIRE_BLOCK, 1028
.equ CAP_HASH_INIT, 0x811c9dc5
.equ CAP_HASH_MULT, 0x01000193
.equ CAP_CACHE_LINE,   32
.equ CAP_CCR,      0xe000ed14
.equ CAP_CLEAN,    0xe000ef68
.equ CAP_INVALIDATE, 0xe000ef5c
