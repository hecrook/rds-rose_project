#!/bin/bash
#SBATCH --job-name=run_lohhla
#SBATCH --time=10:00:00
#SBATCH --array=1-33
#SBATCH --output=logs/%x_%j_%a.out
#SBATCH --cpus-per-task=2

# Set up environment
BASE_DIR=$(dirname `pwd`)
source ~/.bashrc

# get bam
filelist="${BASE_DIR}/docs/lohhla_patient_list.txt"
PAT="$(sed -n "${SLURM_ARRAY_TASK_ID}p" $filelist | awk '{print $1}')"

### set up variables ###
# bam folder
if [[ "$PAT" == "RADIO_6_Cysectomy" ]]; then
  bamFolder="${BASE_DIR}/data/clean/bam/${PAT}"
else
  bamFolder="${BASE_DIR}/data/clean/bam/${PAT}_FFPE"
fi
# hlaFileDir
if [[ "$PAT" == "RADIO_6_Cysectomy" ]]; then
  hlaFileDir="${BASE_DIR}/data/clean/hla_winners/R6_BL"
elif [[ "$PAT" == "R1_BL" ]]; then
  hlaFileDir="${BASE_DIR}/data/clean/hla_winners/R1_3W"
elif [[ "$PAT" == "R2_BL" ]]; then
  hlaFileDir="${BASE_DIR}/data/clean/hla_winners/R2_30DFU"
else
  hlaFileDir="${BASE_DIR}/data/clean/hla_winners/${PAT}"
fi
# hlaFastaDir
hlaFastaDir=${BASE_DIR}/bin/jhouse_lohhla
# HLA contig text file
HLAContigs="${BASE_DIR}/docs/hla_altcontig_hg38.txt"

echo "------------Running lohhla on "$PAT"---------------"

mkdir -p ${BASE_DIR}/results/lohhla/${PAT}

singularity exec -B $bamFolder -B $hlaFileDir -B $hlaFastaDir -B $BASE_DIR -B $sif_images -B /data/scratch/DMP/UCEC/EVOLIMMU/hcrook/rose_project/tools/lohhla/lohhla/data/ -B $HLAContigs ${sif_images}/althla_nn_chr6_updated_eszter_lohhla.sif \
	Rscript /home/lohhla/LOHHLAscript_verbose.R --patientId $PAT --outputDir ${BASE_DIR}/results/hlaaltcontigs_lohhla/${PAT} \
	--normalBAMfile ${bamFolder}/*Germline.recal.bam --BAMDir=$bamFolder \
	--hlaPath ${hlaFileDir}/*_winners.hla.txt \
	--HLAfastaLoc ${hlaFastaDir}/abc_complete.fasta --HLAexonLoc /home/lohhla/data/hla.dat \
	--genomeBuild hg38 --gatkDir /opt/conda/jar --novoDir /opt/conda/bin \
    --cleanUp FALSE \
    --minCoverageFilter 10 \
    --HLAaltContigs $HLAContigs