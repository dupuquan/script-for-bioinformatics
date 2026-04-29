#!/bin/bash
'''AT1G07360,Zm00001eb375430(9:17230300-17236876)
AT5G07060,Zm00001eb375430(9:17230300-17236876)
AT2G29580,Zm00001eb375430(9:17230300-17236876)
AT2G38770,Zm00001eb018810(1:67349882-67363357)
AT5G56900,Zm00001eb311020(7:103405564-103414081)
AT1G56290,Zm00001eb056720(7:103405564-103414081)'''
#找到的同源基因有如上格式列好，方便读取




CHR1="chr_1_imputed"
CHR2="chr_2_imputed"
CHR3="chr_3_imputed"
CHR4="chr_4_imputed"
CHR5="chr_5_imputed"
CHR6="chr_6_imputed"
CHR7="chr_7_imputed"
CHR8="chr_8_imputed"
CHR9="chr_9_imputed"
CHR10="chr_10_imputed"


mkdir result
#insert a pathway of the file and return a array
insert_txt() {
 local FILE_PATH="$1"
    gene_array=()

    # 逐行读取，保留原始格式，不做任何修改
    while IFS= read -r line; do
        # 跳过空行（可选，如果你想保留空行就删掉这一句）
        [[ -z $line ]] && continue
        
        # 原封不动加入数组
        gene_array+=("$line")
    done < "$FILE_PATH"
}

extract_zm_genes() {
    local line="$1"
    # 按逗号分割，输出所有 Zm 开头的基因
    echo "$line" | tr ',' '\n' | grep '^Zm00001eb'
}

insert_txt "thaliana_zeamays_B73_V5.txt"

for line in "${gene_array[@]}"; do
    # 按逗号分割
    IFS=',' read -ra arr <<< "$line"

    # 第一个 = 拟南芥基因
    ath="${arr[0]}"

    # 遍历剩下所有 = 玉米基因
    for ((i=1; i<${#arr[@]}; i++)); do
        zm_gene="${arr[$i]}"
        [ -z "$zm_gene" ] && continue

        # 提取坐标
        coord=$(echo "$zm_gene" | sed -E 's/.*\((.*)\).*/\1/')
        chr=$(echo "$coord" | cut -d: -f1)
        pos=$(echo "$coord" | cut -d: -f2)
        start=$(echo "$pos" | cut -d- -f1 | tr -d ',')
        end=$(echo "$pos" | cut -d- -f2 | tr -d ',')

        # 染色体名称：chr1, chr2...
        region="chr${chr}:${start}-${end}"
        vcf_file="chr_${chr}_imputed.vcf.gz"
	
        # 输出文件名 = 拟南芥_玉米基因
	zm_id=$(echo "$zm_gene" | sed 's/(.*)//g')
        out_raw="result/${ath}_${zm_id}.vcf"
	out_snp="result/${ath}_${zm_id}.SNP.vcf"     # 仅SNP
        out_indel="result/${ath}_${zm_id}.InDel.vcf" # 仅InDel
        out_hq="result/${ath}_${zm_id}.HQ.vcf"       # 高质量SNP+InDel(DR2≥0.5)

        echo "============================================="
        echo "拟南芥：$ath"
        echo "玉米基因：$zm_gene"
        echo "区域：$region"
        echo "输出：$out"

        bcftools view -r "$region" "$vcf_file" -O z -o "$out_raw"
	bcftools view -v snps "$out_raw" -O z -o "$out_snp"
	bcftools view -v indels "$out_raw" -O z -o "$out_indel"
	bcftools view -v snps,indels "$out_raw" -O u | bcftools filter -i 'DR2>=0.5' -O z -o "$out_hq"
    done
done
