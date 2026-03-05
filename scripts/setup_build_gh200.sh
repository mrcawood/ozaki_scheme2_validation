#!/usr/bin/env bash
# Setup and build Ozaki Scheme II reference implementation (GEMMul8) for GH200
# Non-interactive. Saves build logs to artifacts/build/gh200/
# Run on compute node with GPU access (CUDA module loaded).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_LOG="${REPO_ROOT}/artifacts/build/gh200/build_log.txt"
DEPS_ROOT="${REPO_ROOT}/deps"
GEMMUL8_SRC="${DEPS_ROOT}/GEMMul8"
GEMMUL8_BUILD="${GEMMUL8_SRC}/GEMMul8"
GEMMUL8_REPO="https://github.com/RIKEN-RCCS/GEMMul8.git"

mkdir -p "$(dirname "$BUILD_LOG")"
mkdir -p "$DEPS_ROOT"

exec > >(tee "$BUILD_LOG") 2>&1

echo "=== setup_build_gh200.sh started $(date) ==="

# Detect CUDA_PATH
if [[ -n "${CUDA_HOME:-}" ]]; then
  CUDA_PATH="$CUDA_HOME"
elif [[ -n "${CUDA_PATH:-}" ]]; then
  CUDA_PATH="$CUDA_PATH"
else
  NVCC="$(which nvcc 2>/dev/null)" || true
  if [[ -n "$NVCC" ]]; then
    CUDA_PATH="$(cd "$(dirname "$(dirname "$NVCC")")" && pwd)"
  else
    CUDA_PATH="/usr/local/cuda"
    echo "Warning: nvcc not in PATH, using default CUDA_PATH=$CUDA_PATH"
  fi
fi
echo "CUDA_PATH=$CUDA_PATH"

# GH200 = Hopper (same as H100), compute capability 9.0
GPU_ARCH="${GPU_ARCH:-90}"

# Clone GEMMul8 if not present
if [[ ! -d "$GEMMUL8_SRC/.git" ]]; then
  echo "Cloning GEMMul8..."
  git clone --depth 1 "$GEMMUL8_REPO" "$GEMMUL8_SRC"
else
  echo "GEMMul8 already cloned, updating..."
  (cd "$GEMMUL8_SRC" && git fetch origin main && git checkout main && git pull origin main || true)
fi

# Record version for reproducibility
(cd "$GEMMUL8_SRC" && echo "commit: $(git rev-parse HEAD)" && echo "url: $(git config --get remote.origin.url)") | tee "${REPO_ROOT}/artifacts/references/implementation_version.txt"

# Build
echo "Building from $GEMMUL8_BUILD..."
cd "$GEMMUL8_BUILD"
make clean 2>/dev/null || true
make -j$(nproc 2>/dev/null || echo 8) \
  BACKEND=cuda \
  CUDA_PATH="$CUDA_PATH" \
  GPU_ARCH="$GPU_ARCH"

echo "=== Build completed $(date) ==="
echo "Library: $GEMMUL8_BUILD/lib/libgemmul8.so"
ls -la "$GEMMUL8_BUILD/lib/" 2>/dev/null || ls -la "$GEMMUL8_BUILD/"*.a "$GEMMUL8_BUILD/"*.so 2>/dev/null || true
