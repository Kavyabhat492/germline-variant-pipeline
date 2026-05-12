import subprocess
import glob

r1_files = glob.glob("../data/*R1*.fastq.gz")

def run_fastqc(r1, r2):
    subprocess.run([
        "fastqc", r1, r2, "-o", "../qc/"
    ])

def run_fastp(r1, r2, t1, t2, sample):
    subprocess.run([
        "fastp", "-i", r1, "-I", r2, "-o", t1, "-O", t2, "-h",  f"../qc/{sample}_fastp.html", "-j", f"../qc/{sample}_fastp.json"
    ])

def run_bwa(t1, t2, sam):
    with open(sam, "w") as f:
        subprocess.run([
            "bwa", "mem", "../ref/hg38.fa", t1, t2
        ], stdout = f)

def run_bam(sam, bam):
    with open(bam, "wb") as ba:
        subprocess.run([
            "samtools", "view", "-b", sam
        ], stdout = ba)

def run_sorted_bam(bam, sorted_bam):
    subprocess.run([
        "samtools", "sort", bam, "-o", sorted_bam])

def run_index(sorted_bam):
    subprocess.run([
        "samtools", "index", sorted_bam
    ])

def run_vcf(sorted_bam, vcf):
    subprocess.run(
        f"bcftools mpileup -f ../ref/hg38.fa -Ou {sorted_bam} | bcftools call -mv -Ov -o {vcf}",
        shell = True
    )

def run_avinput(vcf, avinput):
    subprocess.run(
        f"perl {annovar_tool}convert2annovar.pl -format vcf4 {vcf} > {avinput}",
        shell = True
    )

def run_annovar(avinput, annovar_tool, sample):
    subprocess.run(
        f"perl {annovar_tool}table_annovar.pl {avinput} {annovar_tool}humandb/ -buildver hg38 -out ../annovar/{sample}_annotated -remove -protocol refGene -operation g -nastring .",
        shell = True
    )
annovar_tool = "/home/kavya/annovar/"

for r1 in r1_files:
    r2 = r1.replace("_R1_", "_R2_")
    print("Processing files", r1, r2)

    run_fastqc(r1, r2)
    
    t1 = r1.replace("../data/", "../trimmed/").replace("fastq.gz", "trimmed.fastq.gz")
    t2 = t1.replace("_R1_", "_R2_")
    sample = r1.split("/")[-1].split("_R1_")[0]
    run_fastp(r1, r2, t1, t2, sample)
    
    sam = f"../alignment/{sample}.sam"
    run_bwa(t1, t2, sam)
    
    bam = f"../alignment/{sample}.bam"
    run_bam(sam, bam)

    sorted_bam = f"../alignment/{sample}_sorted.bam"
    run_sorted_bam(bam, sorted_bam)

    run_index(sorted_bam)

    vcf = f"../results/{sample}.vcf"
    run_vcf(sorted_bam, vcf)

    avinput = f"../annovar/{sample}.avinput"
    run_avinput(vcf, avinput)

    run_annovar(avinput, annovar_tool, sample)
