#!/usr/bin/env bash

set -euo pipefail

REFERENCE_DIR="data/reference"

FASTA="$REFERENCE_DIR/Chlamydomonas_reinhardtii.Chlamydomonas_reinhardtii_v5.5.dna.toplevel.fa"

GTF="$REFERENCE_DIR/Chlamydomonas_reinhardtii.Chlamydomonas_reinhardtii_v5.5.63.gtf"

INDEX_DIR="$REFERENCE_DIR/hisat2_index"

INDEX_PREFIX="$INDEX_DIR/chlamydomonas_v5.5"

SPLICE_SITES="$REFERENCE_DIR/chlamydomonas_v5.5_splice_sites.txt"

THREADS=4

mkdir -p "$INDEX_DIR"

if [[ ! -f "$FASTA" ]]; then
    echo "Error: reference FASTA not found:"
    echo "$FASTA"
    exit 1
fi

if [[ ! -f "$GTF" ]]; then
    echo "Error: GTF annotation not found:"
    echo "$GTF"
    exit 1
fi

echo "Extracting known splice sites from the GTF"

hisat2_extract_splice_sites.py \
    "$GTF" \
    > "$SPLICE_SITES"

echo "Splice sites saved to:"
echo "$SPLICE_SITES"

if [[ -f "${INDEX_PREFIX}.1.ht2" && -f "${INDEX_PREFIX}.8.ht2" ]]; then
    echo "HISAT2 index already exists. Skipping index build."
else
    echo "Building HISAT2 index"

    hisat2-build \
        -p "$THREADS" \
        "$FASTA" \
        "$INDEX_PREFIX"

    echo "HISAT2 index build complete"
fi

echo "Reference preparation complete"
