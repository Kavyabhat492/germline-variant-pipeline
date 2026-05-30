nextflow.enable.dsl=2

include {fastqc} from "./modules/fastqc"
include {multiqc} from "./modules/fastqc"

include {fastp} from "./modules/fastp"

include {bwa_align} from "./modules/bwa"
include {sam_bam} from "./modules/bwa"
include {sorted_bam} from "./modules/bwa"
include {bam_index} from "./modules/bwa"

include {bcftools_vcf} from "./modules/bcf" 

include {add_read_groups} from "./modules/gatk"
include {add_read_group_index} from "./modules/gatk"
include {mark_duplicates} from "./modules/gatk"
include {mark_duplicates_index} from "./modules/gatk"
include {gatk_haplotype_vcf} from "./modules/gatk"

include {convert_bcf_avinput} from "./modules/annovar"
include {convert_gatk_avinput} from "./modules/annovar"
include {bcf_annovar} from "./modules/annovar"
include {gatk_annovar} from "./modules/annovar"


workflow{
reads = Channel.fromPath(params.reads)
read_pairs = Channel.fromFilePairs(params.reads)

fastqc_out = fastqc(reads)
multiqc(
    fastqc_out[0].collect(),
    fastqc_out[1].collect()
)

fastp_out = fastp(read_pairs)

ref = file(params.ref)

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
gatk_haplotype_vcf_out = gatk_haplotype_vcf(mark_duplicates_index_out, ref)

avinput_bcf_out = convert_bcf_avinput(bcftools_vcf_out, params.avinput)
avinput_gatk_out = convert_gatk_avinput(gatk_haplotype_vcf_out, params.avinput)

bcf_annovar(avinput_bcf_out, Channel.value(params.annovar), Channel.value(params.humandb))
gatk_annovar(avinput_gatk_out, Channel.value(params.annovar), Channel.value(params.humandb))
}
