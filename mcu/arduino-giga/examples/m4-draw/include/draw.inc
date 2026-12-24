@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ M7 command producer / M4 rasterizer: separate cache lines.
@ ============================================================
.equ DRAW_MAILBOX,       0x30044000
.equ DRAW_MAGIC,         0x31575244
.equ DRAW_FB,            4
.equ DRAW_WIDTH,         8
.equ DRAW_HEIGHT,       12
.equ DRAW_REQUEST,      32
.equ DRAW_LENGTH,       36
.equ DRAW_RESPONSE,     64
.equ DRAW_STATUS,       68
.equ DRAW_COMMAND,      96
.equ DRAW_MAX,          96
.equ DRAW_FRAME,   768000
.equ DRAW_CCR,      0xe000ed14
.equ DRAW_CLEAN,    0xe000ef68
.equ DRAW_INVALIDATE, 0xe000ef5c
.equ DRAW_CLEAN_INVALIDATE, 0xe000ef70
