# ==============================================================================
# Project:     asm-linux-maintenance (original: Standalone ESP32-C3 Vectorized Checksum Utility)
# File:         bin2hexascii_uint8.s
# Author:      agguro
# Date:        August 14, 2026
# Description: Branchless binary to hex-ASCII conversion.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
#
# Copyright 2026 agguro
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# ==============================================================================

    .section .text
    .p2align 2
# Read the low byte of a0, returning the high digit in bits 8–15
# and low digit in bits 0–7. Clobbers a1–a3 and t0.
    .global bin2hexascii_uint8
    .type   bin2hexascii_uint8, @function
bin2hexascii_uint8:
    srli    a1, a0, 4
    andi    a1, a1, 15
    andi    a0, a0, 15
    li      a2, 7
    .irp    digit, a1, a0
    sltiu   a3, \digit, 10
    xori    a3, a3, 1
    addi    \digit, \digit, '0'
    mul     a3, a3, a2
    add     \digit, \digit, a3  # Skip punctuation before A
    .endr
    slli    t0, a1, 8
    or      a0, a0, t0
    ret
    .size   bin2hexascii_uint8, .-bin2hexascii_uint8

    .section .note.GNU-stack,"",@progbits
