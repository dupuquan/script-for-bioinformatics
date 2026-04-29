#!/bin/bash
#snpEFF软件需要提前下载好，并建库，随后使用脚本获取注释，一般在第八列，我们关注移码突变和终止子出现或者消失。
for vcf in AT*.InDel.vcf; do
  java -jar snpEff.jar -htmlStats Anno.${vcf}.html -stats Anno${vcf}.txt B73V5  "$vcf" > "Annotated.$vcf"
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
done

for vcf in AT*.SNP.vcf; do
  java -jar snpEff.jar -htmlStats Anno.${vcf}.html -stats Anno.${vcf}.txt B73V5  "$vcf" > "Annotated.$vcf"
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
done
