nextflow.enable.dsl=2

process fastqc{
    publishDir "qc/", mode: "copy"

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
    publishDir "trimmed/", pattern: "*_trimmed.fastq.gz", mode: 'copy'
    publishDir "qc/", pattern: "*.html", mode: 'copy'
    publishDir "qc/", pattern: "*.json", mode: 'copy'
    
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
    publishDir "alignment/", pattern: "*.sam", mode: 'copy'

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
    publishDir "alignment/", pattern: "*.bam", mode: 'copy'
    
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
    publishDir "alignment/", pattern:"*.sorted.bam", mode: "copy"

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
    publishDir "alignment/", pattern: "*.bai", mode: "copy"

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}.sorted.bam.bai")

    script:
    """
    samtools index ${bam}    

    """ 

}

process add_read_groups{
    publishDir "alignment/", pattern: "*.rg.bam", mode: "copy"

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple  val(sample_id), path("${sample_id}.rg.bam") 

    script:
    """
    gatk AddOrReplaceReadGroups\
    -I ${bam} \
    -O ${sample_id}.rg.bam \
    -RGID ${sample_id} \
    -RGLB lib1 \
    -RGPL ILLUMINA \
    -RGPU unit1 \
    -RGSM ${sample_id}
    """
}

process add_read_group_index{
    publishDir "alignment/", pattern: "*.rg.bai", mode: "copy"

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}.rg.bam.bai")

    script:
    """
    samtools index ${bam}

    """

}

process mark_duplicates{
    publishDir "alignment/", pattern: "*.dedup.bam", mode: "copy"
 
    input:
    tuple val(sample_id), path(bam)
 
    output:
    tuple val(sample_id), path("${sample_id}.dedup.bam")

    script:
    """
    gatk MarkDuplicates \
    -I ${bam} \
    -O ${sample_id}.dedup.bam \
    -M ${sample_id}.metrics.txt

    """
}

process mark_duplicates_index{
    publishDir "alignment/", pattern: "*.dedup.bai", mode: "copy"

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path(bam), path("${sample_id}.dedup.bam.bai")

    script:
    """
    samtools index ${bam}

    """

}

process bcftools_vcf{
    publishDir "results/", pattern: "*.vcf", mode: "copy"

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

process gatk_haplotype_vcf{
    publishDir "results/", pattern: "*.gatk.vcf", mode: "copy"

    input:
    tuple val(sample_id), path(bam), path(bai)
    path(ref)
    path(ref_fai)
    path(ref_dict)


    output:
    tuple val(sample_id), path("${sample_id}.gatk.vcf")

    script:
    """
    gatk HaplotypeCaller \
    -I ${bam} \
    -R ${ref} \
    -O ${sample_id}.gatk.vcf

    """
}

process convert_bcf_avinput{
    publishDir "annovar/", pattern: "*.bcf.avinput", mode: "copy"

    input:
    tuple val(sample_id), path(vcf)
    val(avinput)    

    output:
    tuple val(sample_id), path("${sample_id}.bcf.avinput")

    script:
    """
    perl ${avinput} -format vcf4 ${vcf} > ${sample_id}.bcf.avinput

    """  
}

process convert_gatk_avinput{
    publishDir "annovar/", pattern: "*.gatk.avinput", mode: "copy"

    input:
    tuple val(sample_id), path(vcf)
    val(avinput)

    output:
    tuple val(sample_id), path("${sample_id}.gatk.avinput")

    script:
    """
    perl ${avinput} -format vcf4 ${vcf} > ${sample_id}.gatk.avinput

    """
}

process bcf_annovar{
    publishDir "annovar/", pattern: "*_bcf_annotated*", mode: "copy"

    input:
    tuple val(sample_id), path(avinput)
    val(annovar)
    val(humandb)    

    output:
    tuple val(sample_id), path("${sample_id}_bcf_annotated*")

    script:
    """
    perl ${annovar} ${avinput} ${humandb} -buildver hg38 -out ${sample_id}_bcf_annotated -remove -protocol refGene -operation g -nastring . 

    """
}

process gatk_annovar{
    publishDir "annovar/", pattern: "*_gatk_annotated*", mode: "copy"

    input:
    tuple val(sample_id), path(avinput)
    val(annovar)
    val(humandb)

    output:
    tuple val(sample_id), path("${sample_id}_gatk_annotated*")

    script:
    """
    perl ${annovar} ${avinput} ${humandb} -buildver hg38 -out ${sample_id}_gatk_annotated -remove -protocol refGene -operation g -nastring .

    """
}

workflow{
reads = Channel.fromPath(params.reads)
read_pairs = Channel.fromFilePairs(params.reads)

fastqc(reads)

fastp_out = fastp(read_pairs)

ref = file(params.ref)
ref_fai = file(params.ref_fai)
ref_dict = file(params.ref_dict)

bwa_input = fastp_out.map{sample_id, r1, r2, html, json -> 
    tuple(sample_id, [r1, r2]) 
}

align_out = bwa_align(bwa_input, ref)

sam_bam_out = sam_bam(align_out)

sorted_out = sorted_bam(sam_bam_out)
index_out = bam_index(sorted_out)

add_read_groups_out = add_read_groups(sorted_out) 
add_read_group_index(add_read_groups_out)

mark_duplicates_out = mark_duplicates(add_read_groups_out)
mark_duplicates_index_out = mark_duplicates_index(mark_duplicates_out)

bcftools_vcf_out = bcftools_vcf(sorted_out, ref)
gatk_haplotype_vcf_out = gatk_haplotype_vcf(mark_duplicates_index_out, ref, ref_fai, ref_dict)

avinput_bcf_out = convert_bcf_avinput(bcftools_vcf_out, params.avinput)
avinput_gatk_out = convert_gatk_avinput(gatk_haplotype_vcf_out, params.avinput)

bcf_annovar(avinput_bcf_out, Channel.value(params.annovar), Channel.value(params.humandb))
gatk_annovar(avinput_gatk_out, Channel.value(params.annovar), Channel.value(params.humandb))
}
    
    
	
