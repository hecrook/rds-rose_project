#!/bin/bash
#SBATCH --job-name=hla_manip
#SBATCH --time=10:00:00
#SBATCH --array=0-30
#SBATCH --output=logs/%x_%j_%a.out
#SBATCH --cpus-per-task=2

# Set up unvironment
source ~/.bashrc
module load Mamba
mamba activate tidy
BASE_DIR=$(dirname `pwd`)

# Runs script
germline_hla_file=($(ls /data/scratch/DMP/UCEC/EVOLIMMU/hcrook/rose_project/results/optitype/* | grep -e "/[RP].*Germline"))

${BASE_DIR}/bin/manip_optitype_results.r ${germline_hla_file[$SLURM_ARRAY_TASK_ID]}