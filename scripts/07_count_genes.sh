#!/usr/bin/env bash

set -euo pipefail

ALIGN_DIR="results/alignment"
COUNT_DIR="results/counts"
GTF="data/reference/Chlamydomonas_reinhardtii.Chlamydomonas_reinhardtii_v5.5.63.gtf"
THREADS=4

mkdir -p "$COUNT_DIR"

echo "Starting gene-level counting"

featureCounts \
    -T "$THREADS" \
    -p \
    --countReadPairs \
    -t exon \
    -g gene_id \
    -a "$GTF" \
    -o "$COUNT_DIR/gene_counts.txt" \
    "$ALIGN_DIR"/*.sorted.bam

echo "Gene-level counting complete"
