process bwa_align{
    publishDir "alignment/", pattern: "*.sam", mode: 'copy'

    cpus 4
    memory '8 GB'


    input:
    tuple val(sample_id), path(reads)
    path(ref)

    output:
    tuple val(sample_id), path("${sample_id}.sam")

    script:
    """
    bwa mem -t 4 hg38.fa ${reads[0]} ${reads[1]} > ${sample_id}.sam

    """
}

process sam_bam{
    publishDir "alignment/", pattern: "*.bam", mode: 'copy'

    cpus 2
    memory '2 GB'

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

    cpus 4
    memory '4 GB'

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

    cpus 1
    memory '1 GB'

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}.sorted.bam.bai")

    script:
    """
    samtools index ${bam}

    """

}
