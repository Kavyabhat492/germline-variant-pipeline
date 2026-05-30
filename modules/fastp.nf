process fastp{
    publishDir "trimmed/", pattern: "*_trimmed.fastq.gz", mode: 'copy'
    publishDir "trimmed/", pattern: "*.html", mode: 'copy'
    publishDir "trimmed/", pattern: "*.json", mode: 'copy'

    cpus 2
    memory '2 GB'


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
