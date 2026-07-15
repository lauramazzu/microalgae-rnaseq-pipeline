#!/usr/bin/env bash

set -euo pipefail

RAW_DIR="data/raw"
TRIM_DIR="data/trimmed"
REPORT_DIR="results/qc/trimmed/fastp"
THREADS=4

mkdir -p "$TRIM_DIR" "$REPORT_DIR"

for R1 in "$RAW_DIR"/*_1.fastq.gz
do
    RUN_ID=$(basename "$R1" _1.fastq.gz)
    R2="$RAW_DIR/${RUN_ID}_2.fastq.gz"

    OUT_R1="$TRIM_DIR/${RUN_ID}_1.trimmed.fastq.gz"
    OUT_R2="$TRIM_DIR/${RUN_ID}_2.trimmed.fastq.gz"

    HTML_REPORT="$REPORT_DIR/${RUN_ID}_fastp.html"
    JSON_REPORT="$REPORT_DIR/${RUN_ID}_fastp.json"

    if [[ -f "$OUT_R1" && -f "$OUT_R2" ]]; then
        echo "Skipping $RUN_ID: trimmed files already exist"
        continue
    fi

    echo "Trimming $RUN_ID"

    fastp \
        --in1 "$R1" \
        --in2 "$R2" \
        --out1 "$OUT_R1" \
        --out2 "$OUT_R2" \
        --detect_adapter_for_pe \
        --cut_right \
        --cut_right_window_size 4 \
        --cut_right_mean_quality 20 \
        --qualified_quality_phred 20 \
        --length_required 30 \
        --thread "$THREADS" \
        --html "$HTML_REPORT" \
        --json "$JSON_REPORT"

    echo "Finished $RUN_ID"
done

echo "All runs trimmed"
