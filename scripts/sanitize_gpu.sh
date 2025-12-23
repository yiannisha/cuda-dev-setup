#!/usr/bin/env bash
set -euo pipefail

# Compute Sanitizer catches OOB, races, sync hazards, etc.
compute-sanitizer --tool memcheck "$@"