process convert_gatk_avinput{
    publishDir "annovar/", pattern: "*.gatk.avinput", mode: "copy"

    cpus 1
    memory '1 GB'    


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


process gatk_annovar{
    publishDir "annovar/", pattern: "*_gatk_annotated*", mode: "copy"

    cpus 2
    memory '4 GB'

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

process convert_bcf_avinput{
    publishDir "annovar/", pattern: "*.bcf.avinput", mode: "copy"

    cpus 1
    memory '1 GB'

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

process bcf_annovar{
    publishDir "annovar/", pattern: "*_bcf_annotated*", mode: "copy"

    cpus 2
    memory '4 GB'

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
