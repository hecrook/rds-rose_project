#!/bin/bash
#SBATCH --job-name=align_hla_reads
#SBATCH --partition=smp
#SBATCH --array=34-64
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem-per-cpu=16000
#SBATCH --time=12:00:00
#SBATCH --mail-user=hannah.crook@icr.ac.uk
#SBATCH --mail-type=ALL

# Set up environment
source ~/.bashrc
mamba activate bwa_0.7.17
module load SAMtools
BASE_DIR=$(dirname `pwd`)

#set up array
samplesheet="${BASE_DIR}/docs/RADIO_PLUMMB_wes_samplesheet_lohhla.csv"
PAT="$(sed -n "${SLURM_ARRAY_TASK_ID}p" $samplesheet | awk -F',' '{print $1}')"
sample="$(sed -n "${SLURM_ARRAY_TASK_ID}p" $samplesheet | awk -F "," '{print $4}')"

# set up variables
FQ1="$(sed -n "${SLURM_ARRAY_TASK_ID}p" $samplesheet | awk -F "," '{print $6}')"
FQ2="$(sed -n "${SLURM_ARRAY_TASK_ID}p" $samplesheet | awk -F "," '{print $7}')"

# Make output directory
mkdir -p ${BASE_DIR}/results/hla_align/$PAT/

# main command
bwa mem -t 8 $BASE_DIR/docs/chr6_hla_hg38/hg38.chr6.fna $FQ1 $FQ2 | samtools view -b - | samtools sort -@ 8 -o ${BASE_DIR}/results/hla_align/$PAT/${sample}.bam /dev/stdin

samtools index ${BASE_DIR}/results/hla_align/$PAT/${sample}.bam