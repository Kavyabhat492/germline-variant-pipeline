process bcftools_vcf{
    publishDir "results/", pattern: "*.vcf", mode: "copy"

    cpus 2
    memory '4 GB'

    input:
    tuple val(sample_id), path(bam)
    path(ref)

    output:
    tuple val(sample_id), path("${sample_id}.vcf")

    script:
    """
    bcftools mpileup -f hg38.fa -Ou ${bam} | bcftools call -mv -Ov -o ${sample_id}.vcf

    """
}
