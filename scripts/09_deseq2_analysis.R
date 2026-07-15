library(DESeq2)

COUNTS_FILE <- "results/counts/sample_gene_counts.tsv"
METADATA_FILE <- "metadata/sample_metadata.tsv"
OUTPUT_DIR <- "results/deseq2"

dir.create(OUTPUT_DIR, recursive = TRUE, showWarnings = FALSE)

# Read the gene count matrix
counts <- read.delim(
  COUNTS_FILE,
  row.names = 1,
  check.names = FALSE
)

# Read the sample metadata
metadata <- read.delim(
  METADATA_FILE,
  row.names = 1
)

# Make sure count-matrix columns and metadata rows match
stopifnot(all(colnames(counts) == rownames(metadata)))

# Set control as the reference condition
metadata$condition <- relevel(
  factor(metadata$condition),
  ref = "control"
)

# Create the DESeq2 dataset
dds <- DESeqDataSetFromMatrix(
  countData = counts,
  colData = metadata,
  design = ~ condition
)

# Remove genes with very little sequencing evidence
keep <- rowSums(counts(dds)) >= 10
dds <- dds[keep, ]

cat("Genes retained after filtering:", nrow(dds), "\n")

# Run DESeq2
dds <- DESeq(dds)

# Extract nitrogen starvation vs control results
res <- results(
  dds,
  contrast = c(
    "condition",
    "nitrogen_starvation",
    "control"
  ),
  alpha = 0.05
)

# Order genes by adjusted p-value
res <- res[order(res$padj), ]

# Save all differential-expression results
write.csv(
  as.data.frame(res),
  file = file.path(
    OUTPUT_DIR,
    "nitrogen_starvation_vs_control_all_results.csv"
  )
)

# Save statistically significant genes
sig <- subset(
  as.data.frame(res),
  !is.na(padj) & padj < 0.05
)

write.csv(
  sig,
  file = file.path(
    OUTPUT_DIR,
    "nitrogen_starvation_vs_control_significant.csv"
  )
)

cat("Significant genes (FDR < 0.05):", nrow(sig), "\n")

# Save normalized counts
normalized_counts <- counts(dds, normalized = TRUE)

write.csv(
  as.data.frame(normalized_counts),
  file = file.path(
    OUTPUT_DIR,
    "normalized_counts.csv"
  )
)

cat("DESeq2 analysis complete\n")


# --------------------------------------------------
# PCA analysis
# --------------------------------------------------

library(ggplot2)

FIGURE_DIR <- "results/figures"

dir.create(
  FIGURE_DIR,
  recursive = TRUE,
  showWarnings = FALSE
)

# Variance-stabilizing transformation
vsd <- vst(dds, blind = FALSE)

# Calculate PCA coordinates
pca_data <- plotPCA(
  vsd,
  intgroup = "condition",
  returnData = TRUE
)

# Calculate percentage of variance explained
percent_var <- round(
  100 * attr(pca_data, "percentVar"),
  2
)

# Save PCA coordinates
write.table(
  pca_data,
  file = file.path(FIGURE_DIR, "pca_coordinates.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

# Create PCA plot
pca_plot <- ggplot(
  pca_data,
  aes(
    x = PC1,
    y = PC2,
    color = condition,
    label = name
  )
) +
  geom_point(size = 4) +
  geom_text(
    vjust = -1,
    show.legend = FALSE
  ) +
  xlab(paste0("PC1: ", percent_var[1], "% variance")) +
  ylab(paste0("PC2: ", percent_var[2], "% variance")) +
  ggtitle("PCA of Chlamydomonas RNA-seq samples") +
  theme_bw()

# Save PCA plot
ggsave(
  filename = file.path(FIGURE_DIR, "pca_plot.png"),
  plot = pca_plot,
  width = 8,
  height = 6,
  dpi = 300
)

cat("PCA analysis complete\n")



# --------------------------------------------------
# Sample-distance heatmap
# --------------------------------------------------

library(pheatmap)

sample_dist <- dist(t(assay(vsd)))
sample_dist_matrix <- as.matrix(sample_dist)

rownames(sample_dist_matrix) <- colnames(vsd)
colnames(sample_dist_matrix) <- colnames(vsd)

png(
  filename = file.path(FIGURE_DIR, "sample_distance_heatmap.png"),
  width = 1800,
  height = 1600,
  res = 250
)

pheatmap(
  sample_dist_matrix,
  clustering_distance_rows = sample_dist,
  clustering_distance_cols = sample_dist,
  main = "Sample distances"
)

dev.off()

write.table(
  sample_dist_matrix,
  file = file.path(FIGURE_DIR, "sample_distance_matrix.tsv"),
  sep = "\t",
  quote = FALSE
)

cat("Sample-distance heatmap complete\n")



# --------------------------------------------------
# Differential-expression summary
# --------------------------------------------------

res_df <- as.data.frame(res)

res_df$regulation <- "other"

res_df$regulation[
  !is.na(res_df$padj) &
  res_df$padj < 0.05 &
  res_df$log2FoldChange >= 1
] <- "upregulated"

res_df$regulation[
  !is.na(res_df$padj) &
  res_df$padj < 0.05 &
  res_df$log2FoldChange <= -1
] <- "downregulated"

regulation_counts <- table(res_df$regulation)

print(regulation_counts)

write.table(
  as.data.frame(regulation_counts),
  file = file.path(OUTPUT_DIR, "regulation_summary.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

cat("Differential-expression summary complete\n")



# --------------------------------------------------
# MA plot
# --------------------------------------------------

png(
  filename = file.path(FIGURE_DIR, "ma_plot.png"),
  width = 1800,
  height = 1600,
  res = 250
)

plotMA(
  res,
  alpha = 0.05,
  ylim = c(-15, 15),
  main = "MA plot: Nitrogen starvation vs control"
)

dev.off()

cat("MA plot complete\n")



# --------------------------------------------------
# Volcano plot
# --------------------------------------------------

volcano_df <- as.data.frame(res)

volcano_df$gene_id <- rownames(volcano_df)

volcano_df$regulation <- "other"

volcano_df$regulation[
  !is.na(volcano_df$padj) &
  volcano_df$padj < 0.05 &
  volcano_df$log2FoldChange >= 1
] <- "upregulated"

volcano_df$regulation[
  !is.na(volcano_df$padj) &
  volcano_df$padj < 0.05 &
  volcano_df$log2FoldChange <= -1
] <- "downregulated"

volcano_df$minus_log10_padj <- -log10(volcano_df$padj)

volcano_plot <- ggplot(
  volcano_df,
  aes(
    x = log2FoldChange,
    y = minus_log10_padj,
    color = regulation
  )
) +
  geom_point(
    alpha = 0.6,
    size = 1.2,
    na.rm = TRUE
  ) +
  geom_vline(
    xintercept = c(-1, 1),
    linetype = "dashed"
  ) +
  geom_hline(
    yintercept = -log10(0.05),
    linetype = "dashed"
  ) +
  xlab("log2 fold change") +
  ylab("-log10 adjusted p-value") +
  ggtitle("Volcano plot: Nitrogen starvation vs control") +
  theme_bw()

ggsave(
  filename = file.path(FIGURE_DIR, "volcano_plot.png"),
  plot = volcano_plot,
  width = 8,
  height = 6,
  dpi = 300
)

cat("Volcano plot complete\n")



# --------------------------------------------------
# Top differentially expressed genes
# --------------------------------------------------

res_df$gene_id <- rownames(res_df)

top_upregulated <- res_df[
  res_df$regulation == "upregulated",
]

top_upregulated <- top_upregulated[
  order(top_upregulated$log2FoldChange, decreasing = TRUE),
]

top_upregulated <- head(top_upregulated, 20)


top_downregulated <- res_df[
  res_df$regulation == "downregulated",
]

top_downregulated <- top_downregulated[
  order(top_downregulated$log2FoldChange),
]

top_downregulated <- head(top_downregulated, 20)


write.table(
  top_upregulated[
    , c("gene_id", "baseMean", "log2FoldChange", "padj")
  ],
  file = file.path(OUTPUT_DIR, "top20_upregulated.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)


write.table(
  top_downregulated[
    , c("gene_id", "baseMean", "log2FoldChange", "padj")
  ],
  file = file.path(OUTPUT_DIR, "top20_downregulated.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

cat("Top differentially expressed gene tables complete\n")
