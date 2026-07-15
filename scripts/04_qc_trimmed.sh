#!/usr/bin/env bash

set -euo pipefail

TRIM_DIR="data/trimmed"
QC_DIR="results/qc/trimmed/fastqc"
THREADS=4

mkdir -p "$QC_DIR"

echo "Starting FastQC on trimmed FASTQ files"

fastqc \
    "$TRIM_DIR"/*.fastq.gz \
    --outdir "$QC_DIR" \
    --threads "$THREADS"

echo "FastQC complete"

echo "Starting MultiQC"

multiqc \
    "$QC_DIR" \
    --outdir "$QC_DIR" \
    --filename multiqc_trimmed.html \
    --force

echo "Trimmed-read QC complete"
