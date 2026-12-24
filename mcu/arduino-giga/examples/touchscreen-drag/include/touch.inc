@ =============================================================================
@ Touch request / response: separate cache lines, logical 800x480 landscape.
@ =============================================================================
.equ TOUCH_MAILBOX,    0x30044000
.equ TOUCH_MAGIC,      0x31484354
.equ TOUCH_FB,         4
.equ TOUCH_WIDTH,      8
.equ TOUCH_HEIGHT,     12
.equ TOUCH_INIT,       16
.equ TOUCH_SEQ,        32
.equ TOUCH_COUNT,      36
.equ TOUCH_X,          40
.equ TOUCH_Y,          44
.equ TOUCH_ACK,        64
.equ TOUCH_SIZE,       64
.equ TOUCH_START_X,    24
.equ TOUCH_START_Y,    208
.equ TOUCH_MAX_X,      (800 - TOUCH_SIZE)
.equ TOUCH_MAX_Y,      (480 - TOUCH_SIZE)

.equ GT911_SWITCH1,    0x804d
.equ GT911_STATUS,     0x814e
.equ GT911_POINT1,     0x814f
.equ GT911_READY,      0x80
.equ GT911_ORIGINAL,   0x40

@ M4 local drag model: x,y, finger offset, capture mode.
.equ DRAG_X,          0
.equ DRAG_Y,          4
.equ DRAG_DX,         8
.equ DRAG_DY,         12
.equ DRAG_MODE,       16
.equ DRAG_IDLE,       0
.equ DRAG_ACTIVE,     1
.equ DRAG_BLOCKED,    2
