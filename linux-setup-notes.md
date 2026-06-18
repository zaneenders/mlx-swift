# Linux setup notes for mlx-swift

Personal notes from getting `mlx-swift` building on Linux (GPU/CUDA path via SwiftPM).

- **Machine:** tower (`192.168.1.177`)
- **OS:** Ubuntu 24.04.4 LTS (noble), x86_64
- **Repo:** `/home/zane/Developer/mlx-swift`
- **Last updated:** 2026-06-17

---

## Toolchains

| Tool | Version | Notes |
|------|---------|-------|
| Swift | `main-snapshot-2026-05-27` (6.5-dev) | via swiftly; `.swift-version` in repo |
| Swift (also installed) | 6.3.2 (default), 6.2.4 | `swiftly list` |
| CUDA nvcc | 12.9.86 | `/usr/local/cuda` → `/usr/local/cuda-12.9` |
| CUDA (also installed) | 12.6.3 | `cuda-toolkit-12-6` |
| Clang (Swift bundled) | 21.0.0 | host compiler for nvcc via `-ccbin` |
| GPU | NVIDIA GeForce RTX 3060 Ti | compute 8.6, driver 610.43.02 |

---

## Installed apt packages

```text
cuda-toolkit-12-6                    12.6.3-1
cuda-toolkit-12-9                    12.9.2-1
libcudnn9-cuda-12                    9.23.2.1-1
libcudnn9-dev-cuda-12                9.23.2.1-1
libcudnn9-headers-cuda-12            9.23.2.1-1
libnccl-dev                          2.30.7-1+cuda13.3
libnccl2                             2.30.7-1+cuda13.3
libopenblas-dev                      0.3.26+ds-1ubuntu0.1
liblapack-dev                        3.12.0-3build1.1
gfortran                             4:13.2.0-7ubuntu1
```

CPU math libs (`openblas`, `blas`, `lapack`, `gfortran`) are linked by `Package.swift` on Linux.

---

## NVIDIA CUDA repository (if starting fresh)

```bash
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/cuda-keyring_1.1-1_all.deb
sudo dpkg -i cuda-keyring_1.1-1_all.deb
sudo apt update
```

Example install (versions may vary):

```bash
sudo apt install -y cuda-toolkit-12-9 libcudnn9-dev-cuda-12 libnccl-dev \
  libopenblas-dev liblapack-dev gfortran
```

---

## Swift toolchain

```bash
swiftly install main-snapshot-2026-05-27
cd ~/Developer/mlx-swift
swiftly use main-snapshot-2026-05-27
```

---

## SPM CUDA header dependencies (not apt packages)

CMake fetches these automatically. SwiftPM needs local copies under `Source/Cmlx/`:

| Dependency | Version | Source |
|------------|---------|--------|
| CCCL | v3.1.3 | https://github.com/NVIDIA/cccl |
| cudnn-frontend | v1.16.0 | https://github.com/NVIDIA/cudnn-frontend |
| CUTLASS | v4.3.5 | https://github.com/NVIDIA/cutlass |
| NVTX | v3.1.1 | https://github.com/NVIDIA/NVTX |

Fetch them with:

```bash
./scripts/setup-spm-cuda-deps.sh
```

---

## Build commands

```bash
cd ~/Developer/mlx-swift
./scripts/setup-spm-cuda-deps.sh
export PATH="/usr/local/cuda/bin:$PATH"
swift build
swift test   # compiles on x86_64 Linux; some tests may crash at runtime (see below)
```

Optional: override GPU arch for nvcc (default is `-arch native`):

```bash
export CUDA_ARCH=sm_86
```

CPU-only build (no CUDA):

```bash
SPM_CUDA=0 swift build
```

---

## Build fixes applied in this repo (SPM/Linux)

1. **`Package.swift`** — vendored header search paths (`cccl`, `cudnn-frontend`, `cutlass`, `nvtx3`), `CUDNN_FRONTEND_SKIP_JSON_LIB`, exclude `mlx-generated/metal` on Linux.
2. **`Source/Cmlx/CudaBuild.json`** — same header paths for `.cu` compilation.
3. **`Source/Encuda/`** — `-allow-unsupported-compiler` for Clang 21 + nvcc; default `-arch native`.
4. **`scripts/setup-spm-cuda-deps.sh`** — downloads vendored headers.
5. **Tests** — Float16 tests guarded with `#if !arch(x86_64)`; `WiredMemoryTests` no longer calls Metal-only `GPU.deviceInfo()`.

---

## Test status (x86_64 Linux)

`swift test` **compiles and runs** after the guards above. Some tests still **crash at runtime** on the CUDA backend (e.g. `MLXArrayIndexingTests.testFullIndexWriteArray` hits `ndim can not be larger than 10`). Metal-only `MLXFast.metalKernel` tests may also fail. These are upstream/backend limitations, not compile issues.

---

## Known warnings (safe to ignore)

- **`no rule to process file ... .metal`** — Metal kernels are macOS-only; excluded via `mlx-generated/metal`.
- **`std::bind` / `result_of` deprecated** — from vendored MLX CPU backend on GCC 13.
- **`CudaEvent` move assignment** — upstream MLX CUDA header warning.

---

## Verification

```bash
swift --version
nvcc --version
nvidia-smi
ls Source/Cmlx/cudnn-frontend/include/cudnn_frontend.h
```

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `cudnn_frontend.h` not found | SPM missing vendored headers | `./scripts/setup-spm-cuda-deps.sh` |
| `cuda/cmath` not found | CCCL not vendored | same script |
| `unsupported clang version` | Swift Clang 21 vs CUDA 12.6 nvcc | use CUDA 12.9+ and/or `-allow-unsupported-compiler` in encuda |
| `__grid_constant__` / compute_70 | nvcc default arch too old | `-arch native` in encuda (or set `CUDA_ARCH`) |
| `cublasLtMatmulMatrixScale_t` | CUDA toolkit too old | need CUDA 12.8+ (12.9 installed) |
