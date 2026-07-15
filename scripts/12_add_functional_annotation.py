import pandas as pd

RESULTS_FILE = "results/deseq2/annotated_deseq2_results.tsv"
FUNCTION_FILE = "data/reference/CHLAMY_v5_6_annotation_20180801.xlsx"
OUTPUT_FILE = "results/deseq2/functional_annotated_deseq2_results.tsv"

# Load DESeq2 results already annotated with GTF gene names.
results = pd.read_csv(
    RESULTS_FILE,
    sep="\t"
)

# Load the richer Chlamydomonas v5.6 functional annotation table.
function = pd.read_excel(
    FUNCTION_FILE,
    sheet_name="CHLAMY_v5_6_annotation_20180801"
)

# Keep only the annotation columns useful for this project.
function = function[
    [
        "LOCUS_ID",
        "GENENAME_V5_5",
        "genesymbol",
        "definition",
        "comment",
        "experimental_localization",
        "Predalgo",
        "TargetP",
        "tmhmm"
    ]
].copy()

# First matching attempt:
# Match the GTF gene_name, such as Cre12.g551352,
# to the LOCUS_ID column in the functional annotation.
merged = results.merge(
    function,
    left_on="gene_name",
    right_on="LOCUS_ID",
    how="left"
)

# Identify genes that did not receive useful functional annotation
# during the LOCUS_ID match.
unmatched = (
    merged["definition"].isna()
    & merged["genesymbol"].isna()
    & merged["comment"].isna()
)

# Prepare a second lookup table using established gene symbols,
# such as GAPA, PETE, THI1 and PSBP.
symbol_map = (
    function
    .dropna(subset=["genesymbol"])
    .drop_duplicates(subset=["genesymbol"])
)

symbol_lookup = symbol_map.set_index("genesymbol")

columns_to_copy = [
    "LOCUS_ID",
    "GENENAME_V5_5",
    "definition",
    "comment",
    "experimental_localization",
    "Predalgo",
    "TargetP",
    "tmhmm"
]

# Second matching attempt:
# For genes whose GTF gene_name is already a biological symbol,
# match that value against the genesymbol column.
for idx in merged[unmatched].index:
    name = merged.at[idx, "gene_name"]

    if pd.isna(name):
        continue

    if name in symbol_lookup.index:
        row = symbol_lookup.loc[name]

        # Record the matched biological gene symbol.
        merged.at[idx, "genesymbol"] = name

        # Copy the remaining functional annotation fields.
        for col in columns_to_copy:
            merged.at[idx, col] = row[col]

# Reorder columns so the identifiers and functional annotation
# appear before the DESeq2 statistics.
preferred_columns = [
    "gene_id",
    "gene_name",
    "gene_biotype",
    "LOCUS_ID",
    "GENENAME_V5_5",
    "genesymbol",
    "definition",
    "comment",
    "experimental_localization",
    "Predalgo",
    "TargetP",
    "tmhmm",
    "baseMean",
    "log2FoldChange",
    "lfcSE",
    "stat",
    "pvalue",
    "padj"
]

merged = merged[
    [col for col in preferred_columns if col in merged.columns]
]

# Save all DESeq2 genes, including genes that remain unannotated.
merged.to_csv(
    OUTPUT_FILE,
    sep="\t",
    index=False
)

# Count genes with at least one useful functional annotation field.
functional_annotated = (
    merged["genesymbol"].notna()
    | merged["definition"].notna()
    | merged["comment"].notna()
)

print("Total DESeq2 genes:", len(merged))
print(
    "Genes with functional annotation:",
    int(functional_annotated.sum())
)
print(
    "Genes still without functional annotation:",
    int((~functional_annotated).sum())
)
print(f"Saved: {OUTPUT_FILE}")
