mkdir genome_index_STAR_r1
###########################################################################################
#Indexing

echo "Indexing..."
STAR \
--runThreadN 7 \
--runMode genomeGenerate \
--genomeDir genome_index_STAR_r1 \
--genomeFastaFiles /home/uvr1/Data/Genome_Info/FungiDB/CNN_H99_R53/FungiDB-53_CneoformansH99_Genome.fasta \
--sjdbGTFfile /home/uvr1/Data/Genome_Info/FungiDB/CNN_H99_R53/1FungiDB-53_CneoformansH99.gtf \
--sjdbOverhang 149 \
--genomeSAindexNbases 11

echo "....Indexing Finished"
#############################################################################################

echo "#######################################################################################"
echo "FIRST PASS ALLIGNMENT STARTED"
echo "#######################################################################################"
##ctrl1
echo "Ctrl1"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix ctrl_1 \
--readFilesIn YPG_WTB1_R1.fp.fq.gz YPG_WTB1_R2.fp.fq.gz \
--outSJfilterReads Unique
echo "Ctrl1 Finished"
##ctrl2
echo "Ctrl2"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix ctrl_2 \
--readFilesIn YPG_WTB2_R1.fp.fq.gz YPG_WTB2_R2.fp.fq.gz \
--outSJfilterReads Unique
echo "Ctrl2 Finished"

##treat1
echo "Treat1"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix treat_1 \
--readFilesIn YPG_12B1_R1.fp.fq.gz YPG_12B1_R2.fp.fq.gz \
--outSJfilterReads Unique
echo "Treat1 Finished"

##treat2

echo "Treat2"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix treat_2 \
--readFilesIn YPG_12B2_R1.fp.fq.gz YPG_12B2_R2.fp.fq.gz \
--outSJfilterReads Unique
echo "Treat2 Finished"


mkdir 1st_SJ
mv *SJ.out.tab 1st_SJ
mv *Log.final.out 1st_SJ
mv *Log.progress.out 1st_SJ
mv *Log.out 1st_SJ
rm *Aligned.out.sam

#############################################################################################
2nd PASS MAPPING
#############################################################################################

echo "#######################################################################################"
echo "SECOND PASS ALLIGNMENT STARTED"
echo "#######################################################################################"

echo "Ctrl1"
#ctrl1
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix ctrl_1 \
--readFilesIn YPG_WTB1_R1.fp.fq.gz YPG_WTB1_R2.fp.fq.gz \
--outSJfilterReads Unique \
--outSAMstrandField intronMotif \
--outFilterMultimapNmax 1 -sjdbFileChrStartEnd 1st_SJ/ctrl_1SJ.out.tab 1st_SJ/ctrl_2SJ.out.tab  1st_SJ/treat_1SJ.out.tab 1st_SJ/treat_2SJ.out.tab 

echo "Ctrl1 Finished"
##ctrl2
echo "Ctrl2"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix ctrl_2 \
--readFilesIn YPG_WTB2_R1.fp.fq.gz YPG_WTB2_R2.fp.fq.gz \
--outSJfilterReads Unique \
--outSAMstrandField intronMotif \
--outFilterMultimapNmax 1 -sjdbFileChrStartEnd 1st_SJ/ctrl_1SJ.out.tab 1st_SJ/ctrl_2SJ.out.tab 1st_SJ/treat_1SJ.out.tab 1st_SJ/treat_2SJ.out.tab 
echo "Ctrl2 Finished"


##treat1
echo "Treat1"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix treat_1 \
--readFilesIn YPG_12B1_R1.fp.fq.gz YPG_12B1_R2.fp.fq.gz \
--outSJfilterReads Unique \
--outSAMstrandField intronMotif \
--outFilterMultimapNmax 1 -sjdbFileChrStartEnd 1st_SJ/ctrl_1SJ.out.tab 1st_SJ/ctrl_2SJ.out.tab  1st_SJ/treat_1SJ.out.tab 1st_SJ/treat_2SJ.out.tab 

echo "Treat1 Finished"

##treat2
echo "Treat2"
STAR \
--runThreadN 3 \
--genomeDir genome_index_STAR_r1 \
--readFilesCommand zcat \
--outFileNamePrefix treat_2 \
--readFilesIn YPG_12B2_R1.fp.fq.gz YPG_12B2_R2.fp.fq.gz \
--outSJfilterReads Unique \
--outSAMstrandField intronMotif \
--outFilterMultimapNmax 1 -sjdbFileChrStartEnd 1st_SJ/ctrl_1SJ.out.tab 1st_SJ/ctrl_2SJ.out.tab  1st_SJ/treat_1SJ.out.tab 1st_SJ/treat_2SJ.out.tab 
echo "Treat2 Finished"

echo "Sam To Bam Started"

for SAMPLE in ctrl_1 ctrl_2 treat_1 treat_2; do 
	samtools view -bS ${SAMPLE}Aligned.out.sam > ${SAMPLE}Aligned.out.bam
	samtools sort -o ${SAMPLE}Aligned.out_sorted.bam -T ${SAMPLE}_temp ${SAMPLE}Aligned.out.bam 
	samtools index ${SAMPLE}Aligned.out_sorted.bam

done
		
rm *Aligned.out.bam

echo "DONE"
