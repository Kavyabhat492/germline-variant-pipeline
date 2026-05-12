import subprocess
import glob

print ("Pipeline started")

r1_files = glob.glob("../data/*R1*.fastq.gz")

for r1 in r1_files:
    r2 = r1.replace("_R1_", "_R2_")
    print("Processing files", r1, r2)
    
    subprocess.run([
    "fastqc",
    r1,
    r2,
    "-o",
    "../qc/"
    ])
    
    t1 = r1.replace("../data/", "../trimmed/").replace(".fastq.gz", ".trimmed.fastq.gz")
    t2 = t1.replace("_R1_", "_R2_")
    sample =  r1.split("/")[-1].split("_R1_")[0]
    subprocess.run([
    "fastp",
    "-i",
    r1,
    "-I", 
    r2,
    "-o",
    t1,
    "-O",
    t2,
    "-h",
    "../qc/fastp_report.html",
    "-j",
    "../qc/fastp_report.json"
    ])
  
    sam = f"../alignment/{sample}.sam"
    subprocess.run([
    "bwa",
    "mem",
    "../ref/hg38.fa",
    t1,
    t2
    ], stdout = open(sam, "w"))

    bam = f"../alignment/{sample}.bam"
    subprocess.run([
    "samtools",
    "view",
    "-b",
    sam
    ], stdout = open(bam, "w"))

    sorted_bam = f"../alignment/{sample}_sorted.bam"
    subprocess.run([
    "samtools",
    "sort",
    bam,
    "-o",
    sorted_bam
    ])

    subprocess.run([
    "samtools",
    "index",
    sorted_bam
    ])
         
    vcf = f"../results/{sample}.vcf"
    subprocess.run(
        f"bcftools mpileup -f ../ref/hg38.fa -Ou {sorted_bam} | bcftools call -mv -Ov -o {vcf}",
        shell = True
    )
    
    avinput = f"../annovar/{sample}.avinput"
    subprocess.run(
        f"perl /home/kavya/annovar/convert2annovar.pl -format vcf4 {vcf} > {avinput}",
        shell = True
    )

    subprocess.run(
         f"perl /home/kavya/annovar/table_annovar.pl {avinput} /home/kavya/annovar/humandb -buildver hg38 -out ../annovar/{sample}_annotated -remove -protocol refGene -operation g -nastring .",
         shell = True
    )

