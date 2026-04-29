SAMPLE_line=(
"SRR10949328"
)

set -euo pipefail 

REF="../Arabidopsis_thaliana.TAIR10.dna.toplevel.fa"

mkdir bam
#mkdir tmp_picard
THREADS_SAMTOOLS=2
#mkdir bam
for SAMPLE in ${SAMPLE_line[@]};do
	bwa mem -t 2 -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" ${REF} ./${SAMPLE}_1.fastq.gz ./${SAMPLE}_2.fastq.gz|samtools view -@ $THREADS_SAMTOOLS -b -q 2 | samtools fixmate -@ $THREADS_SAMTOOLS - - |samtools sort >bam/${SAMPLE}.sorted.bam
	echo "================================================================================================================="

#	picard FixMateInformation I=bam/${SAMPLE}.sorted.bam O=bam/${SAMPLE}.fix.bam ADD_MATE_CIGAR=true 

#	mv bam/${SAMPLE}.fix.bam bam/${SAMPLE}.sorted.bam

	echo "================================================================================================================="

	picard MarkDuplicates I=bam/${SAMPLE}.sorted.bam O=bam/${SAMPLE}.dedup.bam M=bam/${SAMPLE}.metrics.txt REMOVE_DUPLICATES=true VALIDATION_STRINGENCY=LENIENT READ_NAME_REGEX=null


done
