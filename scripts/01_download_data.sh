#!/usr/bin/env bash

set -euo pipefail

METADATA="metadata/samples.tsv"
RAW_DIR="data/raw"
LOG_DIR="logs"

mkdir -p "$RAW_DIR" "$LOG_DIR"

tail -n +2 "$METADATA" | while IFS=$'\t' read -r sample_id run_accession geo_accession condition time_h replicate
do
    R1="$RAW_DIR/${run_accession}_1.fastq.gz"
    R2="$RAW_DIR/${run_accession}_2.fastq.gz"

    if [[ -f "$R1" && -f "$R2" ]]; then
        echo "Skipping $run_accession: FASTQ files already exist"
        continue
    fi

    echo "Downloading $run_accession from sample $sample_id"

    prefetch "$run_accession"

    fasterq-dump "$run_accession" \
        --split-files \
        --outdir "$RAW_DIR" \
        --threads 4

    gzip "$RAW_DIR/${run_accession}_1.fastq"
    gzip "$RAW_DIR/${run_accession}_2.fastq"

    echo "Finished $run_accession"
done
