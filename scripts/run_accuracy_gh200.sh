#!/usr/bin/env bash
# Run accuracy sweep on GH200
# Usage: run_accuracy_gh200.sh --config configs/gh200.yaml [--dry-run]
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

matrix_sizes=($(grep 'matrix_sizes:' "$CONFIG" | sed 's/.*\[\(.*\)\].*/\1/' | tr ',' ' '))
k_values=($(grep 'k_values:' "$CONFIG" | sed 's/.*\[\(.*\)\].*/\1/' | tr ',' ' '))
variants=($(grep 'variants:' "$CONFIG" | sed 's/.*\[\(.*\)\].*/\1/' | tr ',' ' '))

if [[ ${#matrix_sizes[@]} -eq 0 ]]; then
  matrix_sizes=(256 512 1024)
  k_values=(2 4 6)
  variants=(os2_fast os2_accu)
fi

if $DRY_RUN; then
  echo "[run_accuracy_gh200] DRY RUN - planned actions:"
  echo "  Config: $CONFIG"
  echo "  Matrix sizes N: ${matrix_sizes[*]}"
  echo "  k values: ${k_values[*]}"
  echo "  Variants: ${variants[*]}"
  echo "  Would run accuracy sweep -> artifacts/results/gh200/accuracy.csv"
  exit 0
fi

echo "[run_accuracy_gh200] Accuracy sweep not yet implemented"
exit 1
