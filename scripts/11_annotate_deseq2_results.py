import pandas as pd

RESULTS_FILE = "results/deseq2/nitrogen_starvation_vs_control_all_results.csv"
ANNOTATION_FILE = "results/deseq2/gene_annotation.tsv"
OUTPUT_FILE = "results/deseq2/annotated_deseq2_results.tsv"

# Read DESeq2 results.
results = pd.read_csv(RESULTS_FILE, index_col=0)

# Move gene IDs from the index into a normal column.
results = results.reset_index()
results = results.rename(columns={"index": "gene_id"})

# Read annotation table.
annotation = pd.read_csv(ANNOTATION_FILE, sep="\t")

# Add gene name and biotype to each DESeq2 result.
annotated_results = results.merge(
    annotation,
    on="gene_id",
    how="left"
)

# Put annotation columns near the beginning.
annotated_results = annotated_results[
    [
        "gene_id",
        "gene_name",
        "gene_biotype",
        "baseMean",
        "log2FoldChange",
        "lfcSE",
        "stat",
        "pvalue",
        "padj"
    ]
]

# Save annotated results.
annotated_results.to_csv(
    OUTPUT_FILE,
    sep="\t",
    index=False
)

print(annotated_results.head())
print(f"Annotated genes: {annotated_results['gene_name'].notna().sum()}")
print(f"Total genes: {len(annotated_results)}")
print(f"Saved: {OUTPUT_FILE}")
