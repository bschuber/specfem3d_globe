#!/bin/bash


MODEL=$1

tvel_file=$TAUP_HOME/modelFiles/$MODEL.tvel

echo $MODEL > tmp_model.txt

./xcreate_MCM_1D_taup < tmp_model.txt | tail -n +2 > ${tvel_file}_mantle_part

echo "$MODEL - P" 				> $tvel_file
echo "$MODEL - S" 				>> $tvel_file
cat ${tvel_file}_mantle_part 			>> $tvel_file
cat $TAUP_HOME/modelFiles/PREM_core_part.tvel   >> $tvel_file

taup_create -tvel $tvel_file

if [ $? -eq 0 ]; then mv `basename $tvel_file .tvel`.taup $TAUP_HOME/modelFiles/; fi

ln -s $TAUP_HOME/modelFiles/`basename $tvel_file .tvel`.taup $TAUP_HOME/

rm tmp_model.txt

