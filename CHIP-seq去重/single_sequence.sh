SAMPLE_line=(
"SRR10949303"
"SRR10949304"
"SRR10949305"
"SRR10949306"



)



#mkdir bam
#mkdir tmp_picard
THREADS_SAMTOOLS=2
for SAMPLE in "${SAMPLE_line[@]}";do
	echo "========================================${SAMPLE}==============================================================="

	bwa mem -t 2 -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" ../Arabidopsis_thaliana.TAIR10.dna.toplevel.fa ./${SAMPLE}.fastq.gz |samtools view -@ $THREADS_SAMTOOLS -b -q 2|samtools sort -@ $THREADS_SAMTOOLS  -o "bam/${SAMPLE}.sorted.bam"
	echo "================================================================================================================"

	#samtools view -@ $THREADS_SAMTOOLS -b "bam/${SAMPLE}.sam" | samtools sort -@ $THREADS_SAMTOOLS -o "bam/${SAMPLE}.sorted.bam"

	echo "================================================================================================================="

	picard MarkDuplicates I=bam/${SAMPLE}.sorted.bam O=bam/${SAMPLE}.dedup.bam M=bam/${SAMPLE}.metrics.txt REMOVE_DUPLICATES=true OPTICAL_DUPLICATE_PIXEL_DISTANCE=2500




done
