#!/usr/bin/env bash
# Capture GH200 environment for reproducibility
# Run on compute node with GPU access (e.g. srun -w c608-131 ./scripts/capture_env_gh200.sh)
# Outputs to artifacts/env/gh200/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT="${REPO_ROOT}/artifacts/env/gh200"
mkdir -p "$OUT"

echo "[capture_env_gh200] Capturing to $OUT"

# GPU info
nvidia-smi -q > "$OUT/nvidia-smi-q.txt" 2>&1
nvidia-smi -q -d CLOCK,POWER > "$OUT/nvidia-smi-clock-power.txt" 2>&1

# Toolchain
{
  echo "=== nvcc ==="
  nvcc --version 2>&1 || echo "(not found)"
  echo ""
  echo "=== gcc ==="
  gcc --version 2>&1 || echo "(not found)"
  echo ""
  echo "=== g++ ==="
  g++ --version 2>&1 || echo "(not found)"
  echo ""
  echo "=== cmake ==="
  cmake --version 2>&1 || echo "(not found)"
  echo ""
  echo "=== make ==="
  make --version 2>&1 | head -1 || echo "(not found)"
} > "$OUT/toolchain_versions.txt"

# System info
{
  echo "=== uname -a ==="
  uname -a
  echo ""
  echo "=== /etc/os-release ==="
  cat /etc/os-release 2>/dev/null || echo "(not readable)"
  echo ""
  echo "=== CPU model ==="
  grep -m1 "model name" /proc/cpuinfo 2>/dev/null || echo "(not found)"
  echo ""
  echo "=== RAM ==="
  free -h 2>/dev/null || cat /proc/meminfo | head -5
} > "$OUT/system_info.txt"

# Env vars relevant to CUDA / cuBLAS / determinism
{
  echo "=== Relevant environment variables ==="
  env | grep -E '^(PATH|LD_LIBRARY_PATH|CUDA|CUBLAS|CUDNN|NVIDIA|MODULE|OMP_|OPENMP)' 2>/dev/null || true
  echo ""
  echo "=== Full env (for reference) ==="
  env | sort
} > "$OUT/env_vars.txt"

echo "[capture_env_gh200] Done. Outputs:"
ls -la "$OUT"
