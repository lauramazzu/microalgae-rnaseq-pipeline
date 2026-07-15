# 📊 RNA-seq Analysis Results

This document summarises the main findings of the RNA-seq differential expression analysis of *Chlamydomonas reinhardtii* under nitrogen starvation.

---

# Dataset Summary

| Feature | Value |
|---------|------:|
| Organism | *Chlamydomonas reinhardtii* |
| Experimental conditions | Control (0 h) vs Nitrogen starvation (24 h) |
| Biological replicates | 2 per condition |
| Sequencing runs | 10 |
| Analysis workflow | HISAT2 → featureCounts → DESeq2 |

---

# Quality Control

The sequencing data were first assessed using FastQC and MultiQC.

### Main observations

- High overall sequencing quality.
- Approximately **90% of reads were retained** after trimming.
- No major sequencing issues were detected.
- The trimmed reads showed improved quality profiles.

---

# Read Alignment

RNA-seq reads were aligned to the *Chlamydomonas reinhardtii* reference genome using HISAT2.

### Main observations

- Overall alignment rate between **93–95%** across all samples.
- Sorted BAM files and BAM indexes were successfully generated.
- Alignment quality was consistent across biological replicates.

---

# Gene Quantification

Reads were assigned to genes using featureCounts.

### Main observations

- Approximately **80–83%** of aligned reads were successfully assigned to annotated genes.
- Sequencing runs belonging to the same biological sample were merged before differential expression analysis.

---

# Differential Expression Analysis

Differential expression analysis was performed using DESeq2.

### Summary

| Metric | Value |
|---------|------:|
| Genes analysed | 16,520 |
| Significant genes (FDR < 0.05) | 10,251 |

Major outputs generated:

- Principal Component Analysis (PCA)
- Sample distance heatmap
- MA plot
- Volcano plot

---



# Principal Component Analysis (PCA)

![PCA](docs/figures/pca_plot.png)

The Principal Component Analysis (PCA) provides an overview of the similarity between samples based on their global gene expression profiles.

### Interpretation

- Control samples cluster closely together.
- Nitrogen-starved samples also cluster together.
- The two conditions are clearly separated along the principal components.

This indicates that nitrogen starvation is the major source of variation in the dataset and that the biological replicates are highly consistent.



# Sample Distance Heatmap

![Sample Distance Heatmap](docs/figures/sample_distance_heatmap.png)
## Key Files Generated

| File | Description |
|------|-------------|
| `pca_plot.png` | Principal Component Analysis |
| `sample_distance_heatmap.png` | Sample similarity |
| `ma_plot.png` | Differential expression overview |
| `volcano_plot.png` | Significant gene identification |
| `functional_annotated_deseq2_results.tsv` | Complete annotated differential expression results |
The sample distance heatmap illustrates the similarity between every pair of biological samples.

### Interpretation

- Biological replicates show the smallest distances.
- Control and nitrogen-starved samples form two distinct clusters.
- No obvious outlier samples are observed.

These results confirm the high reproducibility of the experiment.


# MA Plot

![MA Plot](docs/figures/ma_plot.png)

The MA plot displays the relationship between average gene expression and the log2 fold change for every gene.

### Interpretation

- Most genes show little or no change in expression (log2 fold change close to zero).
- A subset of genes displays large positive or negative fold changes.
- Differentially expressed genes are observed across a wide range of expression levels.

Overall, the MA plot indicates that nitrogen starvation induces substantial changes in gene expression while the majority of genes remain relatively stable.



# Volcano Plot

![Volcano Plot](docs/figures/volcano_plot.png)

The volcano plot combines the magnitude of expression change with statistical significance.

### Interpretation

- Genes on the right are significantly upregulated.
- Genes on the left are significantly downregulated.
- Genes near the centre show little or no differential expression.

The large number of significant genes reflects the strong transcriptomic response to nitrogen starvation.


# Biological Interpretation

Functional annotation of the most differentially expressed genes revealed biologically meaningful responses to nitrogen starvation.

### Major observations

#### Upregulated genes

Examples include:

- **NRR1** – nitrogen response regulator.
- **AMT4** – ammonium transporter.
- **NRT2.1** – nitrate transporter.
- **NIT1** – nitrate reductase.
- **LAO1** – L-amino acid oxidase.

These genes are involved in nitrogen uptake, transport and assimilation, indicating activation of nitrogen scavenging pathways under nutrient limitation.

#### Downregulated genes

Examples include:

- **LHCB5**
- **LHCA5**
- **LHCBM1**
- **LHCBM3**
- **LHCBM5**
- **PSBX**

These genes are associated with photosynthesis and light-harvesting complexes, suggesting a reduction in photosynthetic activity during nitrogen starvation.

### Overall conclusion

The RNA-seq analysis demonstrates a substantial transcriptional response to nitrogen starvation in *Chlamydomonas reinhardtii*. The observed upregulation of nitrogen acquisition pathways, together with the downregulation of photosynthetic genes, is consistent with the expected physiological adaptation of microalgae to nitrogen limitation.



## Key Files Generated

| File | Description |
|------|-------------|
| `pca_plot.png` | Principal Component Analysis |
| `sample_distance_heatmap.png` | Sample similarity |
| `ma_plot.png` | Differential expression overview |
| `volcano_plot.png` | Significant gene identification |
| `functional_annotated_deseq2_results.tsv` | Complete annotated differential expression results |
