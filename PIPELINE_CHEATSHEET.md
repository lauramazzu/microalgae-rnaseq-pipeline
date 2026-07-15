# Step 1 – Download RNA-seq Data

## Purpose

Download the raw RNA-seq sequencing data from the NCBI Sequence Read Archive (SRA). These sequencing reads are the starting point of the RNA-seq pipeline.

## Input

- SRA Run IDs (SRR accession numbers)
- Internet connection
- SRA Toolkit installed

## Output

- Paired-end FASTQ files

Example:

```
SRR1521680_1.fastq
SRR1521680_2.fastq
```

## Tool

- SRA Toolkit
  - `prefetch`
  - `fasterq-dump`

## What happens?

The SRA Toolkit downloads the sequencing data from the NCBI database and converts it into FASTQ files, which contain the raw sequencing reads together with their quality scores.

Each sample may contain one or more sequencing runs (SRR IDs). If multiple runs belong to the same biological sample, they are kept separate at this stage and merged later during gene quantification.

## Why is this step important?

RNA-seq analysis always starts with raw sequencing reads. Without the FASTQ files, none of the downstream analyses (quality control, alignment or differential expression) can be performed.

## What should I check before continuing?

- ✅ All SRR runs downloaded successfully.
- ✅ FASTQ files were generated.
- ✅ File sizes look reasonable.
- ✅ No download or conversion errors were reported.

---


# Step 2 – Quality Control of Raw Reads

## Purpose

Assess the quality of the raw RNA-seq sequencing reads before any processing. This step helps identify potential sequencing problems and determines whether read trimming is necessary.

## Input

- Raw paired-end FASTQ files

Example:

```
SRR1521680_1.fastq
SRR1521680_2.fastq
```

## Output

- Individual FastQC reports (`.html`)
- FastQC summary files (`.zip`)
- MultiQC report summarising all FastQC results

## Tool

- FastQC
- MultiQC

## What happens?

FastQC analyses each FASTQ file and generates quality metrics describing the sequencing data. MultiQC then combines all FastQC reports into a single interactive report, making it easier to compare all samples.

The quality assessment includes:

- Per-base sequence quality
- Per-sequence quality scores
- GC content
- Sequence length distribution
- Adapter contamination
- Overrepresented sequences
- Duplication levels

## Why is this step important?

Quality control ensures that the sequencing data are suitable for downstream analysis. Detecting issues early prevents poor-quality reads from affecting alignment and differential expression results.

Rather than immediately trimming the reads, this step allows us to understand the overall quality of the dataset and decide whether trimming is required.

## What should I check before continuing?

- ✅ FastQC completed successfully for every FASTQ file.
- ✅ MultiQC report was generated.
- ✅ Most quality metrics passed or showed only minor warnings.
- ✅ Adapter contamination (if present) was identified for removal during trimming.
- ✅ No samples showed unusually poor sequencing quality.

---


# Step 3 – Read Trimming

## Purpose

Remove adapter sequences and low-quality bases from the raw RNA-seq reads to improve alignment accuracy and reduce sequencing artefacts.

## Input

- Raw paired-end FASTQ files

Example:

```
SRR1521680_1.fastq
SRR1521680_2.fastq
```

## Output

- Trimmed paired-end FASTQ files
- HTML quality report
- JSON summary report

Example:

```
SRR1521680_1.trimmed.fastq
SRR1521680_2.trimmed.fastq
```

## Tool

- fastp

## What happens?

fastp scans every sequencing read and:

- Removes adapter sequences.
- Removes low-quality bases from the ends of reads.
- Filters out poor-quality reads.
- Generates quality statistics before and after trimming.

The result is a cleaner dataset that is more suitable for genome alignment.

## Why is this step important?

Sequencing adapters and poor-quality bases can reduce alignment accuracy and introduce noise into downstream analyses.

Trimming improves the overall quality of the reads while retaining as much useful biological information as possible.

In our dataset, approximately **90% of the reads were retained** after trimming, indicating that the original sequencing quality was already high.

## What should I check before continuing?

- ✅ fastp completed without errors.
- ✅ Trimmed FASTQ files were generated.
- ✅ HTML and JSON reports were created.
- ✅ Most reads were retained after trimming.
- ✅ No unexpected loss of sequencing reads occurred.

---


# Step 4 – Quality Control of Trimmed Reads

## Purpose

Evaluate the quality of the trimmed RNA-seq reads and confirm that adapter sequences and low-quality bases were successfully removed.

## Input

- Trimmed paired-end FASTQ files

Example:

```
SRR1521680_1.trimmed.fastq
SRR1521680_2.trimmed.fastq
```

## Output

- FastQC reports for trimmed reads (`.html`)
- FastQC summary files (`.zip`)
- MultiQC report summarising all trimmed samples

## Tool

- FastQC
- MultiQC

## What happens?

FastQC is run again on the trimmed FASTQ files to assess the quality of the cleaned sequencing data.

The new reports are compared with the original FastQC results to verify that trimming improved the overall read quality.

Typical improvements include:

- Removal of adapter contamination
- Improved per-base quality scores
- Fewer overrepresented sequences
- Cleaner overall quality profiles

## Why is this step important?

Trimming should improve the quality of the sequencing reads without removing an excessive number of reads.

This quality control step confirms that the cleaned reads are suitable for genome alignment.

## What should I check before continuing?

- ✅ FastQC completed successfully for all trimmed FASTQ files.
- ✅ MultiQC report was generated.
- ✅ Adapter contamination was removed or substantially reduced.
- ✅ Overall read quality improved compared with the raw reads.
- ✅ Trimmed FASTQ files are ready for genome alignment.

---


# Step 5 – Reference Genome Preparation and HISAT2 Indexing

## Purpose

Prepare the reference genome for RNA-seq alignment by downloading the reference genome and gene annotation, extracting known splice sites, and building the HISAT2 genome index.

## Input

- Reference genome (FASTA)
- Gene annotation (GTF)

Example:

```
Chlamydomonas_reinhardtii.Chlamydomonas_reinhardtii_v5.5.dna.toplevel.fa

Chlamydomonas_reinhardtii.Chlamydomonas_reinhardtii_v5.5.63.gtf
```

## Output

- HISAT2 genome index (8 index files)
- Splice site file

Example:

```
chlamydomonas_v5.5.1.ht2
...
chlamydomonas_v5.5.8.ht2

chlamydomonas_v5.5_splice_sites.txt
```

## Tool

- HISAT2
- hisat2_extract_splice_sites.py
- hisat2-build

## What happens?

The reference genome sequence (FASTA) provides the DNA sequence that RNA-seq reads will be aligned against.

The GTF annotation describes the locations of genes, exons and transcripts within the genome.

Known splice sites are extracted from the GTF annotation and supplied to HISAT2 so that the aligner can accurately map RNA-seq reads that span exon–exon junctions.

Finally, HISAT2 builds a searchable genome index that enables fast and efficient alignment of millions of sequencing reads.

## Why is this step important?

Unlike genomic DNA sequencing, RNA-seq reads often span exon–exon junctions because introns have already been removed during RNA processing.

Providing known splice sites improves alignment accuracy by helping HISAT2 correctly align reads that cross exon boundaries.

The genome index allows HISAT2 to rapidly search the reference genome instead of scanning the entire genome for every read.

## What should I check before continuing?

- ✅ Reference FASTA downloaded successfully.
- ✅ GTF annotation matches the reference genome version.
- ✅ Splice site file generated successfully.
- ✅ HISAT2 index completed without errors.
- ✅ Eight HISAT2 index files were created.

---




# Step 6 – RNA-seq Read Alignment

## Purpose

Align the trimmed RNA-seq reads to the reference genome to determine where each sequencing read originated.

## Input

- Trimmed paired-end FASTQ files
- HISAT2 genome index
- Known splice sites

Example:

```
SRR1521680_1.trimmed.fastq
SRR1521680_2.trimmed.fastq

chlamydomonas_v5.5.*
```

## Output

- SAM alignment file
- Sorted BAM file
- BAM index (.bai)

Example:

```
SRR1521680.sam
SRR1521680.sorted.bam
SRR1521680.sorted.bam.bai
```

## Tool

- HISAT2
- SAMtools

## What happens?

HISAT2 compares every RNA-seq read with the reference genome and determines its most likely genomic location.

Because RNA molecules have already been spliced, some reads span exon–exon junctions. HISAT2 uses the known splice sites generated in Step 5 to align these reads accurately.

The resulting SAM file is then:

- Converted to BAM (binary format).
- Sorted by genomic coordinates.
- Indexed to create a `.bai` file for rapid access.

## Why is this step important?

This is the first step where the sequencing reads become biologically meaningful.

By determining where each read aligns in the genome, we can estimate which genes were expressed in each sample.

Sorting and indexing the BAM files prepares them for downstream analysis and allows tools such as featureCounts and genome browsers to access the alignments efficiently.

## What should I check before continuing?

- ✅ HISAT2 completed successfully.
- ✅ Overall alignment rate is high (approximately **93–95%** in this project).
- ✅ SAM files were generated.
- ✅ Sorted BAM files were created.
- ✅ BAM index (.bai) files were created.
- ✅ No alignment errors were reported.

---


# Step 7 – Gene Quantification

## Purpose

Count how many RNA-seq reads are assigned to each gene to measure gene expression levels in every sample.

## Input

- Sorted BAM files
- Gene annotation (GTF)

Example:

```
SRR1521680.sorted.bam

Chlamydomonas_reinhardtii.Chlamydomonas_reinhardtii_v5.5.63.gtf
```

## Output

- Raw gene count tables
- Summary report
- Merged count matrix (one column per biological sample)

Example:

```
gene_counts.txt
gene_counts.txt.summary
sample_gene_counts.tsv
```

## Tool

- featureCounts
- Python (to merge sequencing runs belonging to the same biological sample)

## What happens?

featureCounts compares the genomic coordinates of each aligned read with the gene annotation in the GTF file.

If a read overlaps the exons of a gene, it is assigned to that gene and counted.

The result is a table containing the number of reads mapped to every gene for each sequencing run.

Because some biological replicates were sequenced across multiple SRA runs, the counts from those runs are summed to produce a single count for each biological sample before differential expression analysis.

## Why is this step important?

DESeq2 does not analyse alignment files directly. Instead, it requires a matrix of **raw gene counts**, where:

- Rows represent genes.
- Columns represent biological samples.
- Each value is the number of reads assigned to that gene.

These raw counts provide the basis for estimating gene expression differences between experimental conditions.

## What should I check before continuing?

- ✅ featureCounts completed successfully.
- ✅ A gene count table was generated.
- ✅ The summary report shows a high percentage of assigned reads (approximately **80–83%** in this project).
- ✅ Sequencing runs belonging to the same biological sample were merged correctly.
- ✅ The final count matrix contains one column for each biological replicate.

---


# Step 8 – Prepare the Count Matrix for DESeq2

## Purpose

Prepare the gene count matrix and sample metadata so they can be analysed by DESeq2.

## Input

- Raw gene count table generated by featureCounts
- Sample metadata file

Example:

```
gene_counts.txt

sample_metadata.tsv
```

## Output

- Final gene count matrix

Example:

```
sample_gene_counts.tsv
```

## Tool

- Python (pandas)

## What happens?

The Python script processes the featureCounts output and prepares the data for DESeq2.

The script:

- Removes unnecessary featureCounts columns.
- Merges sequencing runs belonging to the same biological sample.
- Creates one column per biological replicate.
- Preserves raw read counts (no normalization is performed).
- Ensures that the sample names match the metadata file.

The resulting count matrix contains genes as rows and biological samples as columns.

## Why is this step important?

DESeq2 requires two input files:

1. A matrix of raw gene counts.
2. A metadata table describing each biological sample.

Preparing these files correctly ensures that DESeq2 can accurately compare gene expression between experimental conditions.

## What should I check before continuing?

- ✅ The count matrix was generated successfully.
- ✅ One column exists for each biological replicate.
- ✅ Sample names match those in the metadata file.
- ✅ Gene IDs were preserved.
- ✅ Raw counts were not modified or normalized.

---


# Step 9 – Differential Expression Analysis (DESeq2)

## Purpose

Identify genes whose expression levels differ significantly between the control and nitrogen-starved samples.

## Input

- Gene count matrix

```
sample_gene_counts.tsv
```

- Sample metadata

```
sample_metadata.tsv
```

## Output

- Differential expression results
- Normalized count matrix
- PCA plot
- Sample distance heatmap
- MA plot
- Volcano plot
- Lists of significantly upregulated and downregulated genes
- Functionally annotated gene tables

## Tool

- R
- DESeq2
- ggplot2
- pheatmap

## What happens?

DESeq2 performs the statistical analysis in several stages:

1. Imports the count matrix and sample metadata.
2. Filters genes with very low read counts.
3. Estimates size factors to normalize for differences in sequencing depth.
4. Estimates gene dispersion (biological variability).
5. Fits a statistical model for every gene.
6. Calculates:
   - Log2 Fold Change (log2FC)
   - p-value
   - Adjusted p-value (FDR)
7. Identifies significantly differentially expressed genes.

The script also generates several visualisations to assess data quality and interpret the biological response.

## Figures generated

### Principal Component Analysis (PCA)

Shows how samples cluster according to their overall gene expression profiles.

**Purpose**

- Evaluate sample similarity.
- Detect outliers.
- Verify separation between experimental conditions.

---

### Sample Distance Heatmap

Shows the similarity between every pair of samples.

**Purpose**

- Confirm that biological replicates cluster together.
- Assess overall sample quality.

---

### MA Plot

Displays gene expression changes across all genes.

- x-axis: average gene expression.
- y-axis: log2 fold change.

**Purpose**

- Visualise genes that change expression.
- Detect systematic biases.
- Assess the distribution of differential expression.

---

### Volcano Plot

Displays statistical significance versus expression change.

- x-axis: log2 Fold Change.
- y-axis: –log10(adjusted p-value)

**Purpose**

- Identify the most significant upregulated and downregulated genes.
- Highlight genes with both large expression changes and strong statistical support.

---

### Functional Annotation

Significant genes are annotated using the Chlamydomonas functional annotation database to identify known genes and their biological functions.

## Why is this step important?

This is the stage where the biological question is answered.

Rather than analysing individual sequencing reads, DESeq2 compares gene expression between experimental conditions and determines which genes respond significantly to nitrogen starvation.

The resulting gene lists can then be interpreted biologically and used for downstream analyses such as pathway or Gene Ontology (GO) enrichment.

## What should I check before continuing?

- ✅ DESeq2 completed without errors.
- ✅ Size factors and dispersions were successfully estimated.
- ✅ Significant genes were identified.
- ✅ PCA separated the experimental conditions.
- ✅ Biological replicates clustered together.
- ✅ MA and volcano plots were generated.
- ✅ Functional annotation completed successfully.

---



# Phase 2 – Downstream Biological Analysis

Once differential expression analysis has been completed, the significant genes can be explored further to understand the biological response to the experimental condition.

The analyses below build upon the DESeq2 results and provide biological interpretation rather than additional data processing.

---


# Step 10 – Functional Annotation

## Purpose

Assign biological information to differentially expressed genes by linking gene IDs to known gene names, protein functions and curated annotations.

## Input

- DESeq2 results
- Chlamydomonas functional annotation database

## Output

- Annotated DESeq2 results
- Top upregulated genes
- Top downregulated genes

## Tool

- Python (pandas)

## What happens?

The DESeq2 results are merged with the Chlamydomonas v5.6 functional annotation database.

This adds information such as:

- Gene symbol
- Functional description
- Cellular localisation
- Additional curated annotations

Genes that cannot be matched remain in the output table so no differential expression results are lost.

## Why is this step important?

Gene IDs alone provide little biological information.

Functional annotation allows differentially expressed genes to be interpreted in terms of their biological roles and cellular functions.

## What should I check before continuing?

- ✅ Annotation completed successfully.
- ✅ Most genes were successfully matched.
- ✅ Annotated result tables were generated.
- ✅ Top upregulated and downregulated genes can be interpreted biologically.

---


# Step 11 – Biological Interpretation

## Purpose

Interpret the biological meaning of the differential expression results.

## What happens?

The annotated genes are examined to identify biological patterns associated with nitrogen starvation.

Examples observed in this project include:

- Upregulation of nitrogen acquisition and assimilation genes.
- Downregulation of photosynthesis and light-harvesting genes.
- Large transcriptomic changes after 24 hours of nitrogen deprivation.

## Why is this step important?

The objective of RNA-seq is not simply to identify differentially expressed genes but to understand the biological processes responsible for the observed response.

## Future extensions

- Gene Ontology (GO) enrichment
- KEGG pathway analysis
- Heatmaps of selected genes
- Pathway visualisation

---



