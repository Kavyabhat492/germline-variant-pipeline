# Germline variant Calling Pipeline
A modular and dockerized germline variant calling pipeline developed using Nextflow DSL2 integrating FastQC, Fastp, BWA-MEM, SAMtools, BCFtools, GATK HaplotypeCaller, and ANNOVAR.

# Features
- Dockerized reproducible workflow
- Modular Nextflow DSL2 architecture
- Automated quality control and trimming
- Alignment and BAM processing
- Comparative variant calling using BCFtools and GATK
- Functional annotation using ANNOVAR
- Resume support using Nextflow caching
- Resource allocation using CPU and memory directives

## Reproducibility
All tools were executed using version-controlled Docker containers to ensure reproducibility and portability across different computing environments.

## Dataset Used
- Data were retrived from the source - Genome In A Bottle(GIAB) consortium
- Hosting Platform - NCBI FTP
- Sample ID - NIST7035, NIST7086
  (Lane-level FASTQ files were merged prior to downstream analysis.)
- Data Type - Whole Exome Sequencing (WES)
- File Format - FASTQ(.fastq.gz)

## Workflow
Quality control -> Trimming -> Alignment -> SAM_to_BAM conversion -> BAM sorting -> Indexing -> Add or Replace group -> Indexing -> Mark Duplicates -> Indexing -> Variant calling -> Variant annotation

## Requirements
- Nextflow
- FASTQC
- MultiQC
- fastp
- BWA
- samtools
- bcftools
- GATK Haplotype caller
- ANNOVAR

## Tools Used
- Quality control - FASTQC
- Quality report - MultiQC
- Trimming - fastp
- Alignment - BWA-MEM
- SAM -> BAM conversion - samtools
- BAM sorting - samtools sort
- BAM indexing - samtools index
- Variant calling - bcftools mpileup + bcftools call, haplotype variant caller
- Variant annotation - ANNOVAR

## Input
/data/NIST7035_R1.fastq.gz  NIST7035_R2.fastq.gz  NIST7086_R1.fastq.gz  NIST7086_R2.fastq.gz

/ref/hg38.fa

## Output

NIST7035.bcf.avinput, NIST7086.bcf.avinput, NIST7035.gatk.avinput, NIST7086.gatk.avinput, NIST7035_gatk_annotated.hg38_multianno.txt  NIST7086_bcf_annotated.hg38_multianno.txt, NIST7035_bcf_annotated.hg38_multianno.txt, NIST7086_gatk_annotated.hg38_multianno.txt

## Directory Structure
```text
/germline_pipeline/

├── README.md
├── alignment
│   ├── NIST7035.bam
│   ├── NIST7035.dedup.bam
│   ├── NIST7035.rg.bam
│   ├── NIST7035.sam
│   ├── NIST7035.sorted.bam
│   ├── NIST7035.sorted.bam.bai
│   ├── NIST7086.bam
│   ├── NIST7086.dedup.bam
│   ├── NIST7086.rg.bam
│   ├── NIST7086.sam
│   ├── NIST7086.sorted.bam
│   └── NIST7086.sorted.bam.bai
├── annovar
│   ├── NIST7035.bcf.avinput
│   ├── NIST7035.gatk.avinput
│   ├── NIST7035_bcf_annotated.hg38_multianno.txt
│   ├── NIST7035_gatk_annotated.hg38_multianno.txt
│   ├── NIST7086.bcf.avinput
│   ├── NIST7086.gatk.avinput
│   ├── NIST7086_bcf_annotated.hg38_multianno.txt
│   └── NIST7086_gatk_annotated.hg38_multianno.txt
├── data
│   ├── Lane_file
│   ├── NIST7035_R1.fastq.gz
│   ├── NIST7035_R2.fastq.gz
│   ├── NIST7086_R1.fastq.gz
│   └── NIST7086_R2.fastq.gz
├── main.nf
├── modules
│   ├── annovar.nf
│   ├── bcf.nf
│   ├── bwa.nf
│   ├── fastp.nf
│   ├── fastqc.nf
│   └── gatk.nf
├── multiqc
│   └── multiqc_report.html
├── nextflow.config
├── qc
│   ├── NIST7035_R1_fastqc.html
│   ├── NIST7035_R1_fastqc.zip
│   ├── NIST7035_R2_fastqc.html
│   ├── NIST7035_R2_fastqc.zip
│   ├── NIST7086_R1_fastqc.html
│   ├── NIST7086_R1_fastqc.zip
│   ├── NIST7086_R2_fastqc.html
│   └── NIST7086_R2_fastqc.zip
├── ref
│   ├── hg38.dict
│   ├── hg38.fa
│   ├── hg38.fa.amb
│   ├── hg38.fa.ann
│   ├── hg38.fa.bwt
│   ├── hg38.fa.fai
│   ├── hg38.fa.pac
│   └── hg38.fa.sa
├── results
│   ├── NIST7035.gatk.vcf
│   ├── NIST7035.vcf
│   ├── NIST7086.gatk.vcf
│   └── NIST7086.vcf
└── trimmed
    ├── NIST7035.html
    ├── NIST7035.json
    ├── NIST7035_R1_trimmed.fastq.gz
    ├── NIST7035_R2_trimmed.fastq.gz
    ├── NIST7086.html
    ├── NIST7086.json
    ├── NIST7086_R1_trimmed.fastq.gz
    └── NIST7086_R2_trimmed.fastq.gz
`

## Running the Pipeline

nextflow run main.nf
