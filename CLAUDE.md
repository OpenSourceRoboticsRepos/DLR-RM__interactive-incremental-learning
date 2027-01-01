# CLAUDE.md

## What it is
LOCI (RA-L 2025, 10.1109/LRA.2025.3542209): task-parameterised kernelized movement primitives (TP-KMP) with local
via-points, new frames added at run time and stiffness from epistemic/aleatoric uncertainty. Pure Python, CPU, no ROS.

## Run
- `pip install -e .`; `python interactive_incremental_learning/main.py --experiment 0123 --plot`
  (0 generalization, 1 via-points, 2 new frame, 3 stiffness = Figs. 7-8). Figures are written beside the sources.
- `python -m pytest tests` (33 tests; they check that things run, not the numbers).

## Architecture
- `__init__.py: initialize_tpkmp` loads `data/tpkmp_all_data_storage.pickle` (4 demonstrations, 2 frames each) and trains.
- `common/gmm.py` GMM + GMR gives the reference distribution; `common/kmp.py` eqs. (2)-(4), `add_viapoints`;
  `common/tp_kmp.py` one KMP per frame, product of Gaussians (`fuse_predictions`), placeholder frame.
- `experiments/calculate_variable_stiffness.py` holds eq. (5) and its constants (Table III).
- Order inside vectors: x y z qw qx qy qz. The kernel matrices are 3500 x 3500 (500 points x 7), about 1.5 GB per model.
- The GMM is not seeded: call `np.random.seed` for repeatable output.
- The robot triggers (force, distance, button) and the nearest-frame rule of Algorithm 1 are not in the code.

## Docker (replication files)
- `Dockerfile` (python:3.12-slim, pins in `docker/requirements.txt`, non-root). Default command `docker/demo/run_demo.py`
  runs main.py unmodified in a temporary copy, records the numbers and checks them against `paper_fig7_8.json`
  (vector curves of the paper) and `independent.py` (own implementation of eqs. 1-5).
- `docker/demo/extra_checks.py`: causes of the deviations, leave-one-demonstration-out, seeds (about 12 min, needs 6 GB).
- Known deviations, listed in `KNOWN` of run_demo.py: Fig. 7 right, Fig. 8, target of experiment 1, aleatoric rounding.
