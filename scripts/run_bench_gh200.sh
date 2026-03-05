#!/usr/bin/env bash
# Run performance benchmark sweep on GH200
# Usage: run_bench_gh200.sh --config configs/gh200.yaml [--dry-run]
set -euo pipefail

CONFIG=""
DRY_RUN=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --config)
      CONFIG="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG="${CONFIG:-$REPO_ROOT/configs/gh200.yaml}"

if [[ ! -f "$CONFIG" ]]; then
  echo "Config not found: $CONFIG"
  exit 1
fi

# Parse config (simple YAML; extracts [...] content)
matrix_sizes=($(grep 'matrix_sizes:' "$CONFIG" | sed 's/.*\[\(.*\)\].*/\1/' | tr ',' ' '))
k_values=($(grep 'k_values:' "$CONFIG" | sed 's/.*\[\(.*\)\].*/\1/' | tr ',' ' '))
variants=($(grep 'variants:' "$CONFIG" | sed 's/.*\[\(.*\)\].*/\1/' | tr ',' ' '))

# Fallback if parsing fails
if [[ ${#matrix_sizes[@]} -eq 0 ]]; then
  matrix_sizes=(256 512 1024)
  k_values=(2 4 6)
  variants=(dgemm os2_fast os2_accu)
fi

if $DRY_RUN; then
  echo "[run_bench_gh200] DRY RUN - planned actions:"
  echo "  Config: $CONFIG"
  echo "  Matrix sizes N: ${matrix_sizes[*]}"
  echo "  k values: ${k_values[*]}"
  echo "  Variants: ${variants[*]}"
  echo "  Would run performance sweep -> artifacts/results/gh200/performance.csv"
  exit 0
fi

echo "[run_bench_gh200] Performance sweep not yet implemented"
exit 1
