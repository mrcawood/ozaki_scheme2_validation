# VALIDATION.md — Ozaki Scheme II (arXiv:2504.08009) Replication Checklist

Owner: ____________________  
Primary target: NVIDIA GH200 (Blackwell follow-on)  
Paper: arXiv:2504.08009 (Ozaki Scheme II)  
Start date: ____________   End date: ____________

---

## 0. Ground rules

- [ ] All runs are reproducible from repo root via documented scripts.
- [ ] Every reported number in `summary.md` is backed by a committed artifact (CSV/log/plot).
- [ ] All deviations from the paper are explicitly documented with hypotheses and evidence.
- [ ] No manual edits to results files; regenerate via scripts.

---

## 1. Source of truth: paper + code mapping

### 1.1 Paper claims to validate (GH200)
- [ ] Identify the GH200 performance table/figure(s) to replicate (record exact paper section/table IDs).
- [ ] Identify the GH200 accuracy plot/figure(s) to replicate (record exact paper figure IDs).
- [ ] Identify what the paper uses as DGEMM baseline (cuBLAS call path, data types).

### 1.2 Implementation mapping
- [ ] Confirm which codebase implements Ozaki Scheme II for GPU (e.g., GEMMul8).
- [ ] Record commit hash / release tag of the implementation.
- [ ] Map paper variant names to code switches:
  - [ ] OS II-fast- → ______________________________
  - [ ] OS II-accu- → ______________________________
  - [ ] DGEMM baseline → ___________________________
  - [ ] Ozaki Scheme I comparator (if present) → ____
- [ ] Document any mismatch between paper terminology and code.

Artifacts:
- [ ] `artifacts/references/paper_mapping.md`
- [ ] `artifacts/references/implementation_version.txt`

---

## 2. Environment capture (GH200)

### 2.1 System information
- [ ] Capture GPU info (`nvidia-smi -q`, clocks, power caps).
- [ ] Capture CUDA toolkit version (`nvcc --version`) and driver version.
- [ ] Capture OS + kernel (`uname -a`, `/etc/os-release`).
- [ ] Capture CPU model and RAM.
- [ ] Capture compiler and build tools (`gcc/g++`, `cmake`, `make`, etc.).
- [ ] Capture relevant env vars (at minimum anything affecting cuBLAS / determinism).

Artifacts:
- [ ] `artifacts/env/gh200/nvidia-smi-q.txt`
- [ ] `artifacts/env/gh200/toolchain_versions.txt`
- [ ] `artifacts/env/gh200/system_info.txt`
- [ ] `artifacts/env/gh200/env_vars.txt`

---

## 3. Build + smoke test

### 3.1 Build reproducibility
- [ ] Provide `scripts/setup_build_gh200.sh` (non-interactive).
- [ ] Build succeeds from clean state (document prerequisites if unavoidable).
- [ ] Save build logs.

Artifacts:
- [ ] `scripts/setup_build_gh200.sh`
- [ ] `artifacts/build/gh200/build_log.txt`

### 3.2 Smoke tests
- [ ] Run minimal correctness test (tiny N) for:
  - [ ] DGEMM baseline
  - [ ] Ozaki Scheme II (at least one variant)
- [ ] Confirm output is finite for standard random inputs.
- [ ] Confirm relative error is within sane bounds for smoke case.

Artifacts:
- [ ] `artifacts/runs/<timestamp>/smoke_test/command.txt`
- [ ] `artifacts/runs/<timestamp>/smoke_test/stdout_stderr.txt`
- [ ] `artifacts/runs/<timestamp>/smoke_test/results.json` (or CSV)

---

## 4. Benchmark configuration (canonical)

### 4.1 Config file
- [ ] Create `configs/gh200.yaml` describing:
  - [ ] Matrix sizes (N list)
  - [ ] Moduli count sweep (k list)
  - [ ] Variants enabled
  - [ ] Warmup iterations
  - [ ] Timed iterations
  - [ ] RNG seed strategy
  - [ ] Any determinism settings
- [ ] Confirm configs are consumed by run scripts (no duplicated parameters).

Artifacts:
- [ ] `configs/gh200.yaml`

---

## 5. Performance replication (GH200)

### 5.1 Baseline DGEMM
- [ ] Run DGEMM sweep across N list.
- [ ] Record timing method (events vs wall clock), iterations, warmups.
- [ ] Output `performance.csv` includes at minimum:
  - N, variant, k (blank/NA for DGEMM), time_ms, TFLOPS, notes, run_id

### 5.2 Ozaki Scheme II performance
- [ ] Run OS II-fast- sweep for k list across N list.
- [ ] Run OS II-accu- sweep for k list across N list (if supported).
- [ ] Confirm effective TFLOPS calculation matches paper definition (document formula).
- [ ] Identify where OS II meets/exceeds DGEMM (if applicable) and record crossover N.

Artifacts:
- [ ] `artifacts/results/gh200/performance.csv`
- [ ] `artifacts/runs/<timestamp>/perf/raw_logs/...`

### 5.3 Plotting
- [ ] Plot TFLOPS vs N for key k values + DGEMM baseline.
- [ ] Plot time breakdown if supported by code (optional but recommended).

Artifacts:
- [ ] `analysis/plot_results.py`
- [ ] `artifacts/results/gh200/plots/tflops_vs_n.png`
- [ ] `artifacts/results/gh200/plots/time_breakdown.png` (if available)

---

## 6. Accuracy replication (GH200)

### 6.1 Accuracy metric alignment
- [ ] Confirm accuracy metric used (max element-wise relative error, RMS, etc.).
- [ ] Confirm reference used for error computation:
  - [ ] DGEMM FP64 output
  - [ ] Higher precision reference for small sizes (optional but recommended)
- [ ] Record any special handling of zeros / near-zeros in relative error.

### 6.2 Ozaki Scheme II accuracy sweeps
- [ ] For selected N values (match paper), run accuracy vs k for:
  - [ ] OS II-fast-
  - [ ] OS II-accu- (if supported)
- [ ] Determine k required to reach “DGEMM-level accuracy” (define threshold explicitly).

Artifacts:
- [ ] `artifacts/results/gh200/accuracy.csv`
- [ ] `artifacts/results/gh200/plots/error_vs_k.png`

---

## 7. Extra validation (beyond paper harness)

### 7.1 Distribution coverage
Run accuracy tests for multiple input distributions, same N and k sweep:
- [ ] Uniform(-1, 1)
- [ ] Normal(0, 1)
- [ ] Log-uniform magnitudes (wide dynamic range)
- [ ] Sparse-ish / structured patterns (optional)

### 7.2 Adversarial-ish cases
- [ ] Large dynamic range rows/cols (e.g., scales 1e-12 to 1e+12)
- [ ] Near-cancellation constructions (A and B designed to cancel in sums)
- [ ] Mixed sign + outlier elements

### 7.3 Small-N “ground truth”
For small sizes only (e.g., N <= 64 or 128):
- [ ] Compare against higher precision reference (MPFR / float128 / python mpmath)
- [ ] Record true error vs both DGEMM and high-precision reference

Artifacts:
- [ ] `artifacts/results/gh200/validation_extra/accuracy_by_distribution.csv`
- [ ] `artifacts/results/gh200/validation_extra/notes.md`
- [ ] `artifacts/results/gh200/validation_extra/plots/*.png`

---

## 8. Reproducibility checks

- [ ] Repeat a subset of runs (same config, same node) and confirm results stable within expected tolerance (or bitwise, if claimed).
- [ ] If determinism flags are used, confirm they are enabled and documented.
- [ ] Record run-to-run variance for at least one representative N and k.

Artifacts:
- [ ] `artifacts/results/gh200/reproducibility/repeat_runs.csv`
- [ ] `artifacts/results/gh200/reproducibility/notes.md`

---

## 9. Paper comparison report

### 9.1 Summary report
- [ ] Create `artifacts/results/gh200/summary.md` containing:
  - [ ] What we reproduced (tables/figures matched)
  - [ ] Side-by-side comparison to paper numbers (with citations to exact paper items)
  - [ ] Differences and plausible causes (toolchain, clocks, params)
  - [ ] Conclusion: validated / partially validated / not validated (with evidence)

Artifacts:
- [ ] `artifacts/results/gh200/summary.md`

### 9.2 Final “how to rerun”
- [ ] Document one-liner commands to rebuild + run + regenerate plots.
- [ ] Document expected runtime and output locations.
- [ ] Document hardware assumptions and required modules.

Artifacts:
- [ ] `RUNBOOK.md` (or section in `summary.md`)

---

## 10. Blackwell readiness (future)

- [ ] Ensure scripts accept a config argument (e.g., `--config configs/gh200.yaml`).
- [ ] Avoid GH200-specific hardcoding (paths, SM versions, etc.).
- [ ] Add placeholder `configs/blackwell.yaml` with TODO markers.

Artifacts:
- [ ] `configs/blackwell.yaml` (stub)

---

## 11. Sign-off

- [ ] All artifacts committed and pushed.
- [ ] CI or preflight check added (optional): lint + small smoke test.
- [ ] Final review completed by: _____________________
- [ ] Date: _____________________
