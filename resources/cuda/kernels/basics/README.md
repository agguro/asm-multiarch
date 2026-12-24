# CUDA Kernels: Basics
Collection of fundamental PTX snippets for hardware verification and indexing.

## Build Status
- **Target Architecture:** sm_61 (Pascal)
- **Toolchain:** Meson + ptxas
- **Output:** .cubin

## Requirements
All kernels in this library are:
1. **ABI Proof:** Parameters are loaded strictly from the `.param` space.
2. **Stack Alignment Proof:** Hardware-level execution independent of host stack state.
3. **64-bit Ready:** Full `.address_size 64` support.

## Kernel Manifest

### `gpu_write`
Basic memory access test.
- **Input:** `.param .u64 c` (Destination pointer).
- **Action:** Writes `42.0f` to `c[0]`.
- **Use Case:** Verify Driver API initialization and pointer validity.

### `gpu_clock`
Timing and cycle analysis.
- **Input:** `.param .u64 c` (Destination pointer).
- **Action:** Captures `%clock` before and after a dummy operation.
- **Use Case:** Measuring instruction latency and kernel execution time.

### `gpu_hello`
Thread identity verification.
- **Input:** `.param .u64 result_ptr`.
- **Action:** Writes `%tid.x` to `result_ptr + (tid * 4)`.
- **Use Case:** Validating basic 1D block indexing.

### `gpu_thread_write`
Grid-striding indexing.
- **Input:** `.param .u64 c` (Destination pointer).
- **Action:** Computes `global_idx = (ctaid.x * ntid.x) + tid.x`.
- **Use Case:** Testing multi-block coordination and float conversion logic.

### `gpu_pointertest`
ABI & Parameter debugging.
- **Input:** `.param .u64 a, b, c`.
- **Action:** Stores the raw addresses of `a`, `b`, and `c` into the buffer at `c`.
- **Use Case:** Checking if the host orchestrator passes 64-bit pointers correctly.

## Compilation
To compile this specific set through the root aggregator:
```bash
meson compile -C builddir kernels

---
*Note: Part of a library of snippets focused on ABI-proof and stack alignment proof functions.*