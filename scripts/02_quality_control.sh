#!/usr/bin/env bash

set -euo pipefail

RAW_DIR="data/raw"
QC_DIR="results/qc/raw"
THREADS=4

mkdir -p "$QC_DIR"

echo "Starting FastQC on raw FASTQ files"

fastqc \
    "$RAW_DIR"/*.fastq.gz \
    --outdir "$QC_DIR" \
    --threads "$THREADS"

echo "FastQC complete"

echo "Starting MultiQC"

multiqc \
    "$QC_DIR" \
    --outdir "$QC_DIR" \
    --filename multiqc_raw.html \
    --force

echo "Raw-read QC complete"
