# Germline variant Calling Pipeline
This is an automated, reproducible pipeline.
Initially, this pipeline was executed manually using CLI commands. Later automated using Nextflow DSL2. 

## Dataset Used
- Data were retrived from the source - Genome In A Bottle(GIAB) consortium
- Hosting Platform - NCBI FTP
- Sample ID - NA12878 (HG001)
- Data Type - Whole Exome Sequencing (WES)
- File Format - FASTQ(.fastq.gz)
- Selected Files - NIST7035_TAAGGCGA_L001_R1_001.fastq.gz, NIST7035_TAAGGCGA_L001_R2_001.fastq.gz

## Workflow
Quality control -> Trimming -> Alignment -> SAM_to_BAM conversion -> BAM sorting -> BAM indexing -> Variant calling -> Variant annotation

## Requirements
- Nextflow
- FASTQC
- fastp
- BWA
- samtools
- bcftools
- ANNOVAR

## Tools Used
- Quality control - FASTQC
- Trimming - fastp
- Alignment - BWA-MEM
- SAM -> BAM conversion - samtools
- BAM sorting - samtools sort
- BAM indexing - samtools index
- Variant calling - bcftools mpileup + bcftools call
- Variant annotation - ANNOVAR

## Input
/data/NIST7035_TAAGGCGA_L001_R1_001.fastq.gz, NIST7035_TAAGGCGA_L001_R2_001.fastq.gz

/ref/hg38.fa

## Output

NIST7035_TAAGGCGA_L001.avinput

NIST7035_TAAGGCGA_L001_annotated.hg38_multianno.txt

## Directory Structure
```text
/germline_pipeline/
.
├── README.md
├── alignment
│   ├── NIST7035_TAAGGCGA_L001.bam
│   ├── NIST7035_TAAGGCGA_L001.sam
│   ├── NIST7035_TAAGGCGA_L001.sorted.bam
│   └── NIST7035_TAAGGCGA_L001.sorted.bam.bai
├── annovar
│   ├── NIST7035_TAAGGCGA_L001.avinput
│   └── NIST7035_TAAGGCGA_L001_annotated.hg38_multianno.txt
├── data
│   ├── NIST7035_TAAGGCGA_L001_R1_001.fastq.gz
│   └── NIST7035_TAAGGCGA_L001_R2_001.fastq.gz
├── nextflow.config
├── qc
│   ├── NIST7035_TAAGGCGA_L001.html
│   ├── NIST7035_TAAGGCGA_L001.json
│   ├── NIST7035_TAAGGCGA_L001_R1_001_fastqc.html
│   ├── NIST7035_TAAGGCGA_L001_R1_001_fastqc.zip
│   ├── NIST7035_TAAGGCGA_L001_R2_001_fastqc.html
│   └── NIST7035_TAAGGCGA_L001_R2_001_fastqc.zip
├── ref
│   ├── hg38.fa
│   ├── hg38.fa.amb
│   ├── hg38.fa.ann
│   ├── hg38.fa.bwt
│   ├── hg38.fa.fai
│   ├── hg38.fa.pac
│   └── hg38.fa.sa
├── results
│   └── NIST7035_TAAGGCGA_L001.vcf
├── scripts
│   ├── function_pipeline.py
│   ├── main.nf
│   └── pipeline.py
└── trimmed
    ├── NIST7035_TAAGGCGA_L001_R1_trimmed.fastq.gz
    └── NIST7035_TAAGGCGA_L001_R2_trimmed.fastq.gz
`

## Running the Pipeline

cd scripts/

nextflow run main.nf
