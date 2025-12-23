#!/usr/bin/env bash
set -euo pipefail

OUT="${1:-nsys_report}"
shift || true

# Capture contorl is driven by cudaProfilerStart/Stop in the app.
nsys profile \
    -t cuda,nvtx,osrt \
    --capture-range=cudaProfilerApi \
    --capture-range-end=stop-shutdown \
    -o "${OUT}" \
    "$@"