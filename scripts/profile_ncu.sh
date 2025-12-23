#!/usr/bin/env bash
set -euo pipefail

OUT="${1:-ncu_report}"
shift || true

# Nsight Compute CLI for kernel-level metrics.
ncu --set full --target-processes all --export "${OUT}" "$@"