# Reproducibility package: post-quantum secure aggregation for federated learning in the medical IoT (JSIR manuscript)

## Layout
- `manuscript/` anonymised manuscript (`01_...docx`), supporting documents (`02`-`10`), `figures/` (JPEG and TIFF, greyscale), `inputs/` (JSIR template, guidelines, supplied BibTeX), `build/` (generators)
- `code/` source: `suites.py` (ML-KEM/ML-DSA, X25519/Ed25519, RSA-3072 via the `cryptography` library), `pqsa.py` (protocol), `fl.py` (NumPy FL engine), `run_experiments.py`, `attacks.py`, `bench_primitives.py`, `make_results.py`, `data_prep.py`, `config.py` (seeds)
- `tests/` protocol tests and manuscript checks
- `data/` download instructions and checksums only
- `results/` raw logs (`superseded_uncleaned/` holds the preliminary run on the uncleaned subsample, kept only for the comparison cited in the manuscript) (`logs/runs.jsonl` = one line per run), tables (`numbers.json` = every number cited), figures, protocol-test and attack logs
- `requirements.txt` pinned versions, `Dockerfile`, `run_all.sh`, `MANIFEST.sha256`, `QA_REPORT.md`

## Reproduce
1. Obtain the data as described in `data/README_DATA.md`.
2. Environment: `python3.12 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt` (the manuscript build also needs `pandoc`; the page-count check needs LibreOffice and poppler). Or `docker build -t pqsa . && docker run -v /path/to/WiFI_and_MQTT:/pkg/data/raw/WiFI_and_MQTT pqsa`.
3. One command: `bash run_all.sh` (quick check, about 1 minute: `bash run_all.sh --smoke`).

## Hardware, runtime, determinism
Results were produced on one CPU core with about 4 GB RAM (Python 3.12.3, Linux). Component timings measured in that environment: data subsampling about 30 s; the 145 training and cost runs about 17 min of cumulative run time; attacks and benchmarks a few minutes; the whole pipeline is expected to take about 30 minutes on comparable hardware (estimate from components, not a timed end-to-end rerun). A clean virtual-environment rerun of the smoke test and of one full experiment job reproduced the stored accuracy bit-for-bit (0.676829268292683) on the cleaned data.
Training, partitions, dropout and subsampling are seeded (`code/config.py`). Cryptographic randomness comes from the operating system and is not seeded; aggregation results are independent of it, byte-level traffic is not. Timing results vary with the host.

## Scope and limits
Simulation in one process; modelled (not measured) latency; no real IoMT hardware. See `QA_REPORT.md`.
