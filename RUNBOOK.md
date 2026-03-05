# RUNBOOK — Ozaki Scheme II Validation (arXiv:2504.08009)

## 1. Prerequisites

- GPU node with GH200 (e.g. c608-131 on Vista/TACC)
- CUDA module loaded (`nvcc` in PATH)
- Git

## 2. Build (run on GPU node)

```bash
./scripts/setup_build_gh200.sh
```

Clones GEMMul8 into `deps/GEMMul8`, builds library and tests. Log: `artifacts/build/gh200/build_log.txt`.

## 3. Run-ID convention

Run directories are created under `artifacts/runs/` with the format:

```
artifacts/runs/YYYYMMDD_HHMMSS_<shortdesc>/
```

Example: `artifacts/runs/20260304_143022_smoke_test/`

Each run folder includes:
- `command.txt` — exact command executed
- `stdout_stderr.txt` — combined output
- `env_snapshot.txt` — environment snapshot (relevant vars)

## 4. One-liner rebuild + run

<!-- Document once run scripts are wired -->

## 5. Expected runtime and output locations

<!-- To be filled -->

## 6. Troubleshooting

<!-- Common issues -->
