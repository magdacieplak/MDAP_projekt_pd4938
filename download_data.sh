#!/bin/bash

set -e
set -o pipefail

SAMPLES=("SRR23609079" "SRR23609080" "SRR23609081" "SRR23609082" "SRR23609083" "SRR23609084" "SRR23609085" "SRR23609086")

REF_URL="https://ftp.ensembl.org/pub/release-110/fasta/sars_cov_2/dna/Sars_cov_2.ASM985889v3.dna.toplevel.fa.gz"
REF_FASTA="input/reference/NC_045512.2.fasta"

THREADS=4

echo "Tworzenie struktury katalogów..."

mkdir -p input/raw
mkdir -p input/reference
mkdir -p input/sra
mkdir -p output/qc output/trimmed output/aligned output/variants output/reports

############################################
# FASTQ
############################################

for SAMPLE in "${SAMPLES[@]}"; do
    if [[ -f input/raw/${SAMPLE}_1.fastq && -f input/raw/${SAMPLE}_2.fastq ]]; then
        echo "FASTQ dla ${SAMPLE} już istnieją."
    else
        echo "Pobieranie ${SAMPLE}..."
        prefetch ${SAMPLE} -O input/sra

        fasterq-dump input/sra/${SAMPLE}/${SAMPLE}.sra \
            --split-files \
            --outdir input/raw \
            --threads $THREADS
    fi
done

############################################
# REFERENCJA
############################################

if [[ -f ${REF_FASTA} ]]; then
    echo "Referencja już istnieje."
else
    echo "Pobieranie genomu referencyjnego..."
    wget -O input/reference/ref.fa.gz ${REF_URL}
    gunzip -c input/reference/ref.fa.gz > ${REF_FASTA}
    rm input/reference/ref.fa.gz
fi

echo "Gotowe."
