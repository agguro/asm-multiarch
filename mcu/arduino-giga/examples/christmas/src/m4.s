@ Optional standalone idle image; not built/flashed by the image profile.
.include "include/cortex.m4.inc"
.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    bx lr
.size main, .-main
