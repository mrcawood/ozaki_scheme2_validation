
Objective

Replicate and validate the main claims in arXiv:2504.08009 (“Ozaki Scheme II”), starting on NVIDIA GH200. Produce a reproducible validation harness and commit all artifacts (scripts, logs, plots, tables, environment capture) to our repo so the work can be rerun later and extended to Blackwell when available.

Primary targets:
	1.	Reproduce the paper’s GH200 performance (FP64 emulation via INT8 Tensor Cores) and compare against native cuBLAS DGEMM.
	2.	Reproduce the paper’s accuracy trends vs number of moduli / configuration (fast vs accu variants if available).
	3.	Provide a clean “how to rerun” path + machine/environment capture for long-term reproducibility.

Scope and approach

Use the authors’ implementation if available (GEMMul8 or equivalent) as the baseline reproduction path. If the paper’s code path is ambiguous, prioritize:
	•	Reproducing their reported experimental pipeline as closely as possible (CUDA/cuBLAS calls, matrix sizes, metrics).
	•	Building an independent validation harness (sanity checks + adversarial tests) around their implementation.

Required outputs (must be committed)

Create and commit the following:

1) Environment capture (GH200)
	•	artifacts/env/gh200/ with:
	•	nvidia-smi -q output
	•	nvcc --version, gcc/g++ --version, cmake --version
	•	CUDA driver version, toolkit version, cuBLAS version if obtainable
	•	GPU clocks/power limits (capture nvidia-smi -q -d CLOCK,POWER)
	•	System info: uname -a, /etc/os-release, CPU model, RAM
	•	Compiler flags used, build logs

2) Reproduction harness
	•	scripts/:
	•	setup_build_gh200.sh (or similar) to build dependencies and the target project deterministically
	•	run_bench_gh200.sh to run the full benchmark sweep
	•	run_accuracy_gh200.sh to run accuracy-only sweep
	•	Ensure scripts are non-interactive and emit outputs into artifacts/runs/<timestamp>/...

3) Benchmark datasets / parameters (as code)
	•	Define the benchmark matrix sizes, modulus counts, and variants in a single canonical config file:
	•	e.g. configs/gh200.yaml
	•	Include at minimum:
	•	Matrix sizes N used (match paper tables/figs where possible)
	•	Number of moduli (k) sweep range
	•	Variants: “OS II-fast-” and “OS II-accu-” if present in codebase; otherwise document what maps to what
	•	Number of warmup iterations and timed iterations
	•	Threading/env vars (e.g. CUBLAS_WORKSPACE_CONFIG if relevant)

4) Results, plots, and tables
	•	artifacts/results/gh200/ with:
	•	performance.csv (rows: N, variant, k, time_ms, achieved_tflops, notes)
	•	accuracy.csv (rows: N, variant, k, max_rel_err, rms_rel_err, notes)
	•	summary.md including:
	•	A table comparing our results to the paper’s GH200 numbers (explicitly cite which table/figure)
	•	Notes on deviations (if any)
	•	Observed crossover points: when emulation beats DGEMM (if it does)
	•	Plots (png + source):
	•	TFLOPS vs N for selected k values (and DGEMM baseline)
	•	Error vs k for selected N values
	•	Plot code should be committed (Python script or notebook) under analysis/.

5) Validation beyond “their harness”
Provide an additional set of tests:
	•	Random matrices with different distributions (uniform, normal, log-uniform dynamic range)
	•	Adversarial-ish cases:
	•	large dynamic range (e.g. scales spanning 1e-12 to 1e+12)
	•	near-cancellation patterns
	•	Compare:
	•	output vs cuBLAS DGEMM FP64 (baseline)
	•	for small sizes, optionally vs higher precision (MPFR / python decimal / float128 where feasible) — even if slow, do a few tiny cases to sanity-check “ground truth”
	•	Commit results under artifacts/results/gh200/validation_extra/.

Definition of done

Work is “done” for GH200 when:
	1.	We can run one command (documented) that rebuilds + produces the result CSVs + plots.
	2.	We have a clear mapping from paper claims → our reproduced metrics.
	3.	We can state, with evidence:
	•	Performance: does OS II meet/approach/exceed DGEMM on GH200 at large N? quantify.
	•	Accuracy: how many moduli are required to reach “DGEMM-level” error for representative N? quantify.
	4.	Repo contains enough environment capture to re-run months later and explain drift.

Repo structure guidance (suggested)

/configs
  gh200.yaml
/scripts
  setup_build_gh200.sh
  run_bench_gh200.sh
  run_accuracy_gh200.sh
/analysis
  plot_results.py
/artifacts
  /env/gh200/...
  /runs/<timestamp>/raw_logs/...
  /results/gh200/performance.csv
  /results/gh200/accuracy.csv
  /results/gh200/summary.md
  /results/gh200/plots/*.png

Execution plan (recommended order)
	1.	Locate and build the reference implementation (prefer GEMMul8 if that is what the paper uses).
	2.	Run a tiny smoke test (N=256 or 512) to validate build and correctness.
	3.	Run performance sweep matching the paper’s GH200 section (use the same N values where possible).
	4.	Run accuracy sweep for selected N values (again match paper where possible).
	5.	Generate tables/plots, write summary.md.
	6.	Add extra validation suite (distributions/adversarial).
	7.	Final pass: ensure scripts produce deterministic outputs and all artifacts are committed.

Reporting expectations
	•	Use summary.md as the “top-level report”.
	•	Every claim must be backed by an artifact (CSV row, plot, log snippet).
	•	If you cannot reproduce a claim, do not guess: enumerate hypotheses and show evidence (profiling, parameter mismatch, build drift, etc.).

Future: Blackwell extension

Keep the harness parameterized so we can add configs/blackwell.yaml later and re-run the same scripts with a new target config.

