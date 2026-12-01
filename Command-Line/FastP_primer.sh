#!/bin/bash
#BSUB -P acc_YOUR_ALLOCATION       # Allocation account: EDIT THIS LINE (your instructor will give you the name)
#BSUB -n 1                         # total number of compute cores
#BSUB -W 00:10                     # walltime in HH:MM
#BSUB -q premium                   # queue
#BSUB -R "rusage[mem=4GB]"         # memory per core; these practice files are tiny (~2 MB each)
#BSUB -o out.%J.%I                 # output log (%J = job ID, %I = array index)
#BSUB -e err.%J.%I                 # error log
#BSUB -L /bin/bash                 # initialize the execution environment

# Primer version of the fastp practice script.
# Everything lives in your personal work directory, so no shared project space is needed.
# The only line you must edit is the allocation account (#BSUB -P) at the top.

module load fastp/0.23.2

# Your course folder in your work directory (created in Step 1 of the exercise)
COURSE_DIR=/sc/arion/work/${USER}/ua_primer

# Where the trimmed reads and fastp reports will go
OUT_DIR=${COURSE_DIR}/trimmed

# The sample list made in Step 2: one sample folder per line
SAMPLE_LIST=${COURSE_DIR}/scripts/samplelist.txt

# Each array task (1, 2, 3, 4) reads its own line of the sample list
SAMPLE_DIR=$(head -n "${LSB_JOBINDEX}" "${SAMPLE_LIST}" | tail -n 1)
SAMPLE_ID=$(basename ${SAMPLE_DIR})

FWD_READ=${SAMPLE_DIR}/${SAMPLE_ID}_1.fastq.gz
REV_READ=${SAMPLE_DIR}/${SAMPLE_ID}_2.fastq.gz

mkdir -p ${OUT_DIR}/${SAMPLE_ID}

echo `date`
echo "Starting fastp trimming ${SAMPLE_ID}"
echo "Forward read: ${FWD_READ}"
echo "Reverse read: ${REV_READ}"

# -i/-I: raw forward and reverse reads; -o/-O: trimmed outputs
# -h/-j: name the HTML and JSON QC reports per sample, so array tasks running
#        at the same time cannot overwrite each other's reports
fastp -i ${FWD_READ} -I ${REV_READ} \
      -o ${OUT_DIR}/${SAMPLE_ID}/${SAMPLE_ID}_R1_trimmed.fastq.gz \
      -O ${OUT_DIR}/${SAMPLE_ID}/${SAMPLE_ID}_R2_trimmed.fastq.gz \
      -h ${OUT_DIR}/${SAMPLE_ID}/${SAMPLE_ID}.fastp.html \
      -j ${OUT_DIR}/${SAMPLE_ID}/${SAMPLE_ID}.fastp.json

echo "Finished fastp trimming ${SAMPLE_ID}"
echo `date`
