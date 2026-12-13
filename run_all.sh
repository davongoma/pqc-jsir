#!/usr/bin/env bash
# One-command reproduction of all results, figures, tables and the manuscript.
# Expected runtime on one CPU core: about 35-45 minutes (see README). Usage: bash run_all.sh [--smoke]
set -euo pipefail
cd "$(dirname "$0")"
export PYTHONHASHSEED=0 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
[ -d data/raw/WiFI_and_MQTT/train ] || { echo "Dataset missing: see data/README_DATA.md"; exit 1; }
mkdir -p results/logs results/tables results/figures
if [ "${1:-}" = "--smoke" ]; then   # quick check (about 2 minutes): audit, primitives, protocol tests, one short job
  (cd code && /tmp/venv_t/bin/python data_prep.py >/dev/null && /tmp/venv_t/bin/python bench_primitives.py >/dev/null) && /tmp/venv_t/bin/python tests/test_protocol.py && exit 0
fi
(cd code && /tmp/venv_t/bin/python data_prep.py && /tmp/venv_t/bin/python data_checks.py >/dev/null)
(cd code && until /tmp/venv_t/bin/python run_experiments.py --budget 100000 | tail -1 | grep -q "all jobs done"; do :; done)
(cd code && /tmp/venv_t/bin/python bench_primitives.py && /tmp/venv_t/bin/python attacks.py >/dev/null)
/tmp/venv_t/bin/python tests/test_protocol.py
(cd code && /tmp/venv_t/bin/python make_results.py >/dev/null)
mkdir -p manuscript/inputs   # place the JSIR template and the .bib in manuscript/inputs (already included)
(cd manuscript/build && /tmp/venv_t/bin/python build_manuscript.py && /tmp/venv_t/bin/python build_support_docs.py)
/tmp/venv_t/bin/python tests/check_manuscript.py
echo "Done. Outputs: results/, manuscript/"
