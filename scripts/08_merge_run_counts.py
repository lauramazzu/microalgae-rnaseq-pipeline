import pandas as pd

COUNTS_FILE = "results/counts/gene_counts.txt"
METADATA_FILE = "metadata/samples.tsv"
OUTPUT_FILE = "results/counts/sample_gene_counts.tsv"

# Read featureCounts output.
# The first line begins with # and should be skipped.
counts = pd.read_csv(COUNTS_FILE, sep="\t", comment="#")

# Read metadata describing which run belongs to which biological sample.
metadata = pd.read_csv(METADATA_FILE, sep="\t")

# Keep the gene ID and run-level count columns.
run_counts = counts.set_index("Geneid").iloc[:, 5:]

# Simplify BAM column names:
# results/alignment/SRR1521680.sorted.bam -> SRR1521680
run_counts.columns = [
    col.split("/")[-1].replace(".sorted.bam", "")
    for col in run_counts.columns
]

# Create an empty sample-level count table.
sample_counts = pd.DataFrame(index=run_counts.index)

# Sum runs belonging to each biological sample.
for sample_id, group in metadata.groupby("sample_id", sort=False):
    runs = group["run_accession"].tolist()
    sample_counts[sample_id] = run_counts[runs].sum(axis=1)

# Save the sample-level count matrix.
sample_counts.to_csv(OUTPUT_FILE, sep="\t")

print(sample_counts.shape)
print(sample_counts.head())
print(f"Saved: {OUTPUT_FILE}")
