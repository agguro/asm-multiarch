@ =============================================================================
@ M7 debugger - shared D2 SRAM layout, separate writer cache lines (32 bytes).
@ FB/width/height intentionally match the existing m4-draw primitives.
@ =============================================================================
.equ DEBUG_MAILBOX, 0x30044000
.equ DEBUG_MAGIC,   0x31474244      @ DBG1
.equ DEBUG_FB,      4
.equ DEBUG_WIDTH,   8
.equ DEBUG_HEIGHT,  12
.equ DEBUG_SEQ,     32             @ M7 publishes after cleaning data
.equ DEBUG_STATE,   36             @ M7-owned state on same cache line
.equ DEBUG_RUNNING, 0
.equ DEBUG_PAUSED,  1
.equ DEBUG_STEP_MAX,16
.equ DEBUG_SCALE,   2
.equ DEBUG_ACK,     64             @ M4 acknowledges after private copy
.equ DEBUG_DATA,    96
.equ DEBUG_WORDS,   23
.equ DEBUG_BYTES,   96             @ rounded up to cache-line size

@ Snapshot indices, relative to DEBUG_DATA (32-bit words).
.equ DEBUG_SP,       13
.equ DEBUG_LR,       14
.equ DEBUG_PC,       15
.equ DEBUG_XPSR,     16
.equ DEBUG_MSP,      17
.equ DEBUG_PSP,      18
.equ DEBUG_CONTROL,  19
.equ DEBUG_PRIMASK,  20
.equ DEBUG_BASEPRI,  21
.equ DEBUG_FAULTMASK,22
