process add_read_groups{
    publishDir "alignment/", pattern: "*.rg.bam", mode: "copy"

    cpus 2
    memory '4 GB'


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

    cpus 1
    memory '2 GB'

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

    cpus 4
    memory '6 GB'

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

    cpus 1
    memory '2 GB'


    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path(bam), path("${sample_id}.dedup.bam.bai")

    script:
    """
    samtools index ${bam}

    """

}

process gatk_haplotype_vcf{
    publishDir "results/", pattern: "*.gatk.vcf", mode: "copy"

    cpus 4
    memory '8 GB'

    input:
    tuple val(sample_id), path(bam), path(bai)
    path(ref)

    output:
    tuple val(sample_id), path("${sample_id}.gatk.vcf")

    script:
    """
    gatk HaplotypeCaller \
    -I ${bam} \
    -R hg38.fa\
    -O ${sample_id}.gatk.vcf

    """
}
