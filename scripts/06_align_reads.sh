#!/usr/bin/env bash

set -euo pipefail

TRIM_DIR="data/trimmed"
ALIGN_DIR="results/alignment"
INDEX="data/reference/hisat2_index/chlamydomonas_v5.5"
SPLICE_SITES="data/reference/chlamydomonas_v5.5_splice_sites.txt"
THREADS=4

mkdir -p "$ALIGN_DIR"

for R1 in "$TRIM_DIR"/*_1.trimmed.fastq.gz
do
    RUN_ID=$(basename "$R1" _1.trimmed.fastq.gz)
    R2="$TRIM_DIR/${RUN_ID}_2.trimmed.fastq.gz"

    BAM_FILE="$ALIGN_DIR/${RUN_ID}.sorted.bam"
    BAI_FILE="${BAM_FILE}.bai"
    SUMMARY_FILE="$ALIGN_DIR/${RUN_ID}_alignment_summary.txt"

    if [[ -f "$BAM_FILE" && -f "$BAI_FILE" ]]; then
        echo "Skipping $RUN_ID: sorted BAM and index already exist"
        continue
    fi

    echo "Aligning $RUN_ID"

    hisat2 \
        -x "$INDEX" \
        -1 "$R1" \
        -2 "$R2" \
        --known-splicesite-infile "$SPLICE_SITES" \
        --threads "$THREADS" \
        --summary-file "$SUMMARY_FILE" \
        2>> logs/hisat2_stderr.log \
    | samtools sort \
        -@ "$THREADS" \
        -o "$BAM_FILE" \
        -

    echo "Indexing $RUN_ID"

    samtools index "$BAM_FILE"

    echo "Finished $RUN_ID"
done

echo "All runs aligned, sorted and indexed"
