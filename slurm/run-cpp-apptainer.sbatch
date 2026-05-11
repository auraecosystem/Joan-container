#!/usr/bin/env bash
#SBATCH --job-name=root-cpp-container
#SBATCH --output=logs/root-cpp-%j.out
#SBATCH --error=logs/root-cpp-%j.err
#SBATCH --time=00:10:00
#SBATCH --mem=2G
#SBATCH --cpus-per-task=2

set -euo pipefail

SIF="${SIF:-root-cpp-analysis.sif}"
CONFIG_DIR="${CONFIG_DIR:-$PWD/configs}"
DATA_DIR="${DATA_DIR:-$PWD/data}"
OUTPUT_DIR="${OUTPUT_DIR:-$PWD/output}"

mkdir -p logs "$OUTPUT_DIR"

apptainer exec \
  --bind "${DATA_DIR}:/data:ro" \
  --bind "${CONFIG_DIR}:/configs:ro" \
  --bind "${OUTPUT_DIR}:/output" \
  "$SIF" \
  root-cpp-analysis --config /configs/example.json
