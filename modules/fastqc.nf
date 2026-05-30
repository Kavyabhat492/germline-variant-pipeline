process fastqc{
    publishDir "qc/", mode: "copy"

    cpus 1
    memory '1 GB'    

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

process multiqc{
    publishDir "multiqc/", pattern: "*.html", mode: "copy"

    cpus 1
    memory '1 GB'

    input :
    path html
    path zip

    output:
    path "*.html"

    script:
    """
    multiqc .
    """
}
