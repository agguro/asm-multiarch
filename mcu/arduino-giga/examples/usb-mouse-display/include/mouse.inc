@ =============================================================================
@ USB mouse mailbox, D2 SRAM, separate cache lines per writer.
@ FB/width/height match m4-draw's existing GNU-as rasterizer.
@ =============================================================================
.equ MOUSE_MAILBOX, 0x30044000
.equ MOUSE_MAGIC,   0x32534f4d
.equ MOUSE_FB,      4
.equ MOUSE_WIDTH,   8
.equ MOUSE_HEIGHT,  12
.equ MOUSE_SEQ,     32
.equ MOUSE_DX,      36
.equ MOUSE_DY,      40
.equ MOUSE_BUTTONS, 44
.equ MOUSE_WHEEL,   48
.equ MOUSE_ACK,     64
.equ MOUSE_X_MAX,   799
.equ MOUSE_Y_MAX,   479
.equ MOUSE_RADIUS,  10
.equ MOUSE_MIN_RADIUS, 2
.equ MOUSE_MAX_RADIUS, 20
.equ MENU_WIDTH, 92
.equ MENU_HEIGHT, 38
.equ SAVE_X, 0
.equ SAVE_Y, 4
.equ SAVE_W, 8
.equ SAVE_H, 12
.equ SAVE_PIXELS, 16
