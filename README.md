# 🌿 Microalgae RNA-seq Differential Expression Pipeline

## Overview

This project presents a complete RNA-seq differential expression workflow for the green microalga *Chlamydomonas reinhardtii* under nitrogen starvation.

Starting from publicly available RNA sequencing data, the pipeline performs quality control, read trimming, genome alignment, gene quantification, differential expression analysis with DESeq2, functional annotation, and biological interpretation of the transcriptomic response.

The project was developed as a hands-on bioinformatics pipeline to strengthen practical skills in RNA-seq data analysis while applying them to a biologically relevant microalgae dataset.


## Objectives

The objectives of this project were to:

- Build a complete RNA-seq differential expression pipeline from raw sequencing data.
- Analyse the transcriptomic response of *Chlamydomonas reinhardtii* to nitrogen starvation.
- Learn and apply standard bioinformatics tools used in RNA-seq analysis.
- Identify differentially expressed genes using DESeq2.
- Perform exploratory data analysis through PCA, sample clustering, MA plots, and volcano plots.
- Annotate significant genes and begin interpreting the biological response to nitrogen starvation.
- Develop a reproducible workflow that can be adapted to future RNA-seq projects.


## Experimental Design

### Organism

- **Species:** *Chlamydomonas reinhardtii*
- **Reference genome:** Chlamydomonas reinhardtii v5.5
- **Annotation:** Ensembl Plants Release 63

### Experimental Conditions

The RNA-seq dataset compares two experimental conditions:

- **Control (0 h)** – cells grown under standard conditions.
- **Nitrogen starvation (24 h)** – cells exposed to nitrogen deprivation for 24 hours.

### Experimental Design

The experiment includes two biological replicates per condition. Each biological replicate was sequenced across multiple SRA runs, which were later merged at the gene-count level prior to differential expression analysis.

### Data Source

- Public RNA-seq dataset downloaded from the NCBI Sequence Read Archive (SRA).


## Pipeline Workflow

The RNA-seq analysis follows the workflow below:

```text
Raw RNA-seq Reads (FASTQ)
            │
            ▼
1. Quality Control (FastQC)
            │
            ▼
2. Read Trimming (fastp)
            │
            ▼
3. Quality Control of Trimmed Reads
   (FastQC + MultiQC)
            │
            ▼
4. Reference Genome Preparation
   • Reference genome (FASTA)
   • Gene annotation (GTF)
   • HISAT2 genome index
            │
            ▼
5. RNA-seq Read Alignment (HISAT2)
            │
            ▼
6. SAM → Sorted BAM → BAM Index
            │
            ▼
7. Gene Quantification (featureCounts)
            │
            ▼
8. Gene Count Matrix Preparation
            │
            ▼
9. Differential Expression Analysis (DESeq2)
            │
            ├── Principal Component Analysis (PCA)
            ├── Sample Distance Heatmap
            ├── MA Plot
            ├── Volcano Plot
            ▼
10. Functional Annotation
            │
            ▼
11. Biological Interpretation
```



## Project Structure

```text
microalgae-rnaseq-pipeline/
│
├── data/
│   ├── raw/                # Raw FASTQ sequencing files
│   ├── trimmed/            # Trimmed FASTQ files
│   └── reference/          # Reference genome, annotation and HISAT2 index
│
├── environment/
│   └── tool_versions.txt   # Software versions used
│
├── logs/                   # Log files generated during the pipeline
│
├── metadata/
│   ├── sample_metadata.tsv
│   ├── samples.tsv
│   └── test_sample.tsv
│
├── results/
│   ├── alignment/
│   ├── counts/
│   ├── deseq2/
│   ├── figures/
│   └── qc/
│
├── scripts/
│   ├── 01_download_data.sh
│   ├── 02_quality_control.sh
│   ├── 03_trim_reads.sh
│   ├── 04_qc_trimmed.sh
│   ├── 05_build_hisat2_index.sh
│   ├── 06_align_reads.sh
│   ├── 07_count_genes.sh
│   ├── 08_merge_run_counts.py
│   ├── 09_deseq2_analysis.R
│   ├── 11_annotate_deseq2_results.py
│   └── 12_add_functional_annotation.py
│
├── .gitignore
└── README.md
```


## Software & Tools

| Software | Purpose |
|----------|---------|
| **FastQC** | Assess the quality of raw and trimmed RNA-seq reads |
| **MultiQC** | Summarise quality control reports into a single report |
| **fastp** | Trim adapters and low-quality bases from sequencing reads |
| **HISAT2** | Align RNA-seq reads to the reference genome |
| **SAMtools** | Convert, sort and index alignment files (SAM/BAM) |
| **featureCounts** | Quantify reads mapped to each gene |
| **Python** | Merge count files and perform functional annotation |
| **R** | Statistical analysis and data visualisation |
| **DESeq2** | Differential gene expression analysis |
| **Git** | Version control and project management |


## Results

### Quality Control

- Raw sequencing reads showed high overall quality.
- Approximately 90% of reads were retained after trimming.
- MultiQC confirmed consistently high-quality sequencing data across all samples.

### Alignment

- HISAT2 achieved an overall alignment rate of approximately **93–95%** across all samples.
- Gene quantification was performed using featureCounts with the Ensembl Plants v63 annotation.

### Differential Expression

- **16,520 genes** were retained for DESeq2 analysis.
- **10,251 genes** were significantly differentially expressed (FDR < 0.05).
- PCA clearly separated control and nitrogen-starved samples.
- Sample distance heatmaps confirmed high similarity between biological replicates.

### Biological Findings

The analysis identified a strong transcriptional response to nitrogen starvation.

Major observations included:

- Upregulation of genes involved in nitrogen acquisition and assimilation.
- Downregulation of photosynthetic and light-harvesting genes.
- Large transcriptomic changes affecting cellular metabolism after 24 hours of nitrogen deprivation.



## Future Work

This project represents the core RNA-seq differential expression workflow. Future developments will include:

- Gene Ontology (GO) enrichment analysis
- KEGG pathway enrichment analysis
- Heatmap of the most differentially expressed genes
- Expression profiles of selected genes involved in nitrogen metabolism and photosynthesis
- Automated report generation
- Containerisation of the pipeline using Docker
- Workflow management with Snakemake or Nextflow


## Data Sources

- RNA-seq dataset: NCBI Sequence Read Archive (SRA)
- Reference genome and gene annotation: Ensembl Plants Release 63
- Functional annotation: Chlamydomonas Resource Center (v5.6 annotation)


## About this Project

This project was developed as a practical bioinformatics exercise to build a complete RNA-seq differential expression pipeline from raw sequencing data through to biological interpretation.

The workflow combines Bash, Python, and R to demonstrate reproducible transcriptomic data analysis while investigating the molecular response of *Chlamydomonas reinhardtii* to nitrogen starvation.
