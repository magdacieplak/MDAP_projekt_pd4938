############################################
# Wczytanie konfiguracji
############################################

configfile: "config.yaml"

SAMPLES = config["samples"]
REF = config["reference"]["fasta"]
THREADS = config["threads"]

############################################
# Cel końcowy
############################################

rule all:
    input:
        expand("output/variants/{sample}.vcf", sample=SAMPLES),
        "output/reports/multiqc_report.html"

############################################
# FASTQC - kontrola jakości
############################################

rule fastqc:
    input:
        r1="input/raw/{sample}_1.fastq",
        r2="input/raw/{sample}_2.fastq"
    output:
        html1="output/qc/{sample}_1_fastqc.html",
        html2="output/qc/{sample}_2_fastqc.html"
    shell:
        """
        fastqc {input.r1} {input.r2} -o output/qc
        """

############################################
# Trimming (fastp)
############################################

rule fastp:
    input:
        r1="input/raw/{sample}_1.fastq",
        r2="input/raw/{sample}_2.fastq"
    output:
        r1="output/trimmed/{sample}_1.trimmed.fastq",
        r2="output/trimmed/{sample}_2.trimmed.fastq"
    threads: 4
    shell:
        """
        fastp -i {input.r1} -I {input.r2} \
              -o {output.r1} -O {output.r2} \
              --thread {threads}
        """

############################################
# Indeksowanie referencji
############################################

rule index_reference:
    input:
        REF
    output:
        REF + ".bwt"
    shell:
        """
        bwa index {input}
        """

############################################
# Mapowanie (BWA MEM)
############################################

rule bwa_mem:
    input:
        ref=REF,
        r1="output/trimmed/{sample}_1.trimmed.fastq",
        r2="output/trimmed/{sample}_2.trimmed.fastq"
    output:
        "output/aligned/{sample}.sam"
    threads: THREADS
    shell:
        """
        bwa mem -t {threads} {input.ref} {input.r1} {input.r2} > {output}
        """

############################################
# Sortowanie BAM
############################################

rule sort_bam:
    input:
        "output/aligned/{sample}.sam"
    output:
        "output/aligned/{sample}.sorted.bam"
    shell:
        """
        samtools sort {input} -o {output}
        """

rule index_bam:
    input:
        "output/aligned/{sample}.sorted.bam"
    output:
        "output/aligned/{sample}.sorted.bam.bai"
    shell:
        """
        samtools index {input}
        """

############################################
# Pokrycie genomu
############################################

rule coverage:
    input:
        "output/aligned/{sample}.sorted.bam"
    output:
        "output/aligned/{sample}.coverage.txt"
    shell:
        """
        samtools depth {input} > {output}
        """

############################################
# Variant Calling (bcftools)
############################################

rule call_variants:
    input:
        bam="output/aligned/{sample}.sorted.bam",
        ref=REF
    output:
        "output/variants/{sample}.vcf"
    shell:
        """
        bcftools mpileup -f {input.ref} {input.bam} | \
        bcftools call -mv -Ov -o {output}
        """

############################################
# MultiQC - raport
############################################

rule multiqc:
    input:
        expand("output/qc/{sample}_{read}_fastqc.html",
               sample=SAMPLES,
               read=["1", "2"])
    output:
        "output/reports/multiqc_report.html"
    shell:
        """
        multiqc output -o output/reports
        """
