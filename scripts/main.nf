nextflow.enable.dsl=2

process fastqc{
    publishDir "../qc/", mode: "copy"

    input:
    path reads 

    script:
    """
    fastqc ${reads} 

    """

    output:
    path "*.html"
    path "*.zip"
}

process fastp{
    publishDir "../trimmed/", pattern: "*_trimmed.fastq.gz", mode: 'copy'
    publishDir "../qc/", pattern: "*.html", mode: 'copy'
    publishDir "../qc/", pattern: "*.json", mode: 'copy'
    
    input:
    tuple val(sample_id), path(reads)

    script:
    """
    fastp \
    -i ${reads[0]} \
    -I ${reads[1]} \
    -o ${sample_id}_R1_trimmed.fastq.gz \
    -O ${sample_id}_R2_trimmed.fastq.gz \
    -h ${sample_id}.html \
    -j ${sample_id}.json
   
    """

    output:
    tuple val(sample_id), path("${sample_id}_R1_trimmed.fastq.gz"), path("${sample_id}_R2_trimmed.fastq.gz"),
        path("${sample_id}.html"),
        path("${sample_id}.json")
}

process bwa_align{
    publishDir "../alignment/", pattern: "*.sam", mode: 'copy'

    input:
    tuple val(sample_id), path(reads)
    val(ref)

    output:
    tuple val(sample_id), path("${sample_id}.sam")

    script:
    """
    bwa mem ${ref} ${reads[0]} ${reads[1]} > ${sample_id}.sam
    
    """
}

process sam_bam{
    publishDir "../alignment/", pattern: "*.bam", mode: 'copy'
    
    input:
    tuple val(sample_id), path(sam)

    output:
    tuple val(sample_id), path("${sample_id}.bam")

    script:
    """
    samtools view -b ${sam} > ${sample_id}.bam
    
    """
}

process sorted_bam{
    publishDir "../alignment/", pattern: "*.sorted.bam", mode: "copy"

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}.sorted.bam")

    script:
    """
    samtools sort ${bam} -o ${sample_id}.sorted.bam   

    """
}

process bam_index{
    publishDir "../alignment/", pattern: "*.bai", mode: "copy"

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}.sorted.bam.bai")

    script:
    """
    samtools index ${bam}    

    """ 

}

process vcf{
    publishDir "../results/", pattern: "*.vcf", mode: "copy"

    input:
    tuple val(sample_id), path(bam)
    path(ref)

    output:
    tuple val(sample_id), path("${sample_id}.vcf")

    script:
    """
    bcftools mpileup -f ${ref} -Ou ${bam} | bcftools call -mv -Ov -o ${sample_id}.vcf     

    """  
}

process convert_avinput{
    publishDir "../annovar/", pattern: "*.avinput", mode: "copy"

    input:
    tuple val(sample_id), path(vcf)
    val(avinput)    

    output:
    tuple val(sample_id), path("${sample_id}.avinput")

    script:
    """
    perl ${avinput} -format vcf4 ${vcf} > ${sample_id}.avinput

    """  
}

process annovar{
    publishDir "../annovar/", pattern: "*annotated*", mode: "copy"

    input:
    tuple val(sample_id), path(avinput)
    val(annovar)
    val(humandb)    

    output:
    tuple val(sample_id), path("${sample_id}_annotated*")

    script:
    """
    perl ${annovar} ${avinput} ${humandb} -buildver hg38 -out ${sample_id}_annotated -remove -protocol refGene -operation g -nastring . 

    """
}

workflow{
reads = Channel.fromPath(params.reads)
read_pairs = Channel.fromFilePairs(params.reads)
//fastqc_input = read_pairs
//    .map{id, reads -> reads}
//    .flatten()
fastqc(reads)

fastp_out = fastp(read_pairs)

ref = Channel.fromPath(params.ref)
bwa_input = fastp_out
    .map{sample_id, r1, r2, html, json -> tuple(sample_id, [r1, r2]) }
align_out = bwa_align(bwa_input, ref)

sam_bam_out = sam_bam(align_out)

sorted_out = sorted_bam(sam_bam_out)

index_out = bam_index(sorted_out)

vcf_out = vcf(sorted_out, ref)

avinput_out = convert_avinput(vcf_out, params.avinput)

annovar(avinput_out, Channel.value(params.annovar), Channel.value(params.humandb))

}
    
    

