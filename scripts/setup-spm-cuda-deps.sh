#!/bin/bash
# Vendor header-only CUDA dependencies for SwiftPM builds on Linux.
# CMake fetches these automatically; SwiftPM needs local copies under Source/Cmlx/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CMLX="$ROOT/Source/Cmlx"

cd "$CMLX"

if [[ ! -f cccl/include/cuda/cmath ]]; then
  echo "Fetching CCCL v3.1.3..."
  curl -fsSL -o /tmp/cccl.zip \
    "https://github.com/NVIDIA/cccl/releases/download/v3.1.3/cccl-v3.1.3.zip"
  rm -rf cccl
  unzip -q /tmp/cccl.zip -d /tmp
  mv /tmp/cccl-v3.1.3 cccl
fi

if [[ ! -f cudnn-frontend/include/cudnn_frontend.h ]]; then
  echo "Fetching cudnn-frontend v1.16.0..."
  rm -rf cudnn-frontend
  git clone --depth 1 --branch v1.16.0 \
    https://github.com/NVIDIA/cudnn-frontend.git cudnn-frontend
fi

if [[ ! -d cutlass/include/cutlass ]]; then
  echo "Fetching CUTLASS v4.3.5..."
  rm -rf cutlass
  git clone --depth 1 --branch v4.3.5 \
  https://github.com/NVIDIA/cutlass.git cutlass
fi

if [[ ! -f nvtx3/c/include/nvtx3/nvtx3.hpp ]]; then
  echo "Fetching NVTX v3.1.1..."
  rm -rf nvtx3
  git clone --depth 1 --branch v3.1.1 https://github.com/NVIDIA/NVTX.git nvtx3
fi

echo "SPM CUDA header dependencies are ready under Source/Cmlx/"
