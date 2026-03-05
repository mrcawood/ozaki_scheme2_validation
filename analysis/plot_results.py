#!/usr/bin/env python3
"""
Generate plots from Ozaki Scheme II benchmark results.
Expects artifacts/results/gh200/performance.csv and accuracy.csv.
"""
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
PERF_CSV = REPO_ROOT / "artifacts" / "results" / "gh200" / "performance.csv"
ACC_CSV = REPO_ROOT / "artifacts" / "results" / "gh200" / "accuracy.csv"
PLOTS_DIR = REPO_ROOT / "artifacts" / "results" / "gh200" / "plots"


def check_csvs():
    """Fail cleanly if required CSVs are missing."""
    missing = []
    if not PERF_CSV.exists():
        missing.append(str(PERF_CSV))
    if not ACC_CSV.exists():
        missing.append(str(ACC_CSV))
    if missing:
        print("Error: Required result files not found:", file=sys.stderr)
        for p in missing:
            print(f"  - {p}", file=sys.stderr)
        print("Run performance and accuracy sweeps first.", file=sys.stderr)
        sys.exit(1)


def main():
    check_csvs()
    PLOTS_DIR.mkdir(parents=True, exist_ok=True)
    # TODO: implement plotting (TFLOPS vs N, error vs k)
    print("Plotting logic not yet implemented. CSVs present.")


if __name__ == "__main__":
    main()
