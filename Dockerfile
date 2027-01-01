# LOCI / TP-KMP (RA-L 2025, 10.1109/LRA.2025.3542209): headless replication image (CPU only).
#
#   docker build -t osrr/dlr-rm__interactive-incremental-learning:demo .
#   docker run --rm --init --network none osrr/dlr-rm__interactive-incremental-learning:demo
#   # authors' tests:
#   docker run --rm --init --network none osrr/dlr-rm__interactive-incremental-learning:demo python -m pytest -q tests
#   # further checks (leave-one-out, seeds, causes of the deviations):
#   docker run --rm --init --network none osrr/dlr-rm__interactive-incremental-learning:demo python docker/demo/extra_checks.py
#
# Add -e OUT_DIR=/out -v <dir>:/out (writable by uid 1000, or --user) to keep the figures and numbers.
FROM python:3.12-slim-bookworm

ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 MPLBACKEND=Agg MPLCONFIGDIR=/tmp/mpl \
    OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2
COPY docker/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
    && useradd --create-home --uid 1000 demo
COPY --chown=demo:demo . /opt/loci
RUN pip install --no-cache-dir --no-deps -e /opt/loci
WORKDIR /opt/loci
USER demo
CMD ["python", "docker/demo/run_demo.py"]
