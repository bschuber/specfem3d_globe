#!/bin/bash

source $SYMLAB_UTILS/scripts/bash_calculator

CORES_PER_NODE=$1

NB_DOUBLING=3 # default in SPECFEM3D_GLOBE
BASE_VALUE=`shcalc 2^$NB_DOUBLING`

echo 'NPROCTOT NPROC_XI     | NEX_XI ->'

MAX_NPROCTOT=20000
MAX_I=`echo $MAX_NPROCTOT/$CORES_PER_NODE | bc` 

#for ((i=1;i<=$MAX_I;i++))
#do 
#    shcalc $i*$CORES_PER_NODE;
#done > Possible_NPROCTOT_with_${CORES_PER_NODE}_cores_per_node.txt

#for ((i=1;i<=50;i++))
#do 
#    shcalc $i*$i*6;
#done > Possible_NPROCTOT_in_SEM3D.txt

#for i in `cat Possible_NPROCTOT_with_${CORES_PER_NODE}_cores_per_node.txt`
for ((ii=1;ii<=$MAX_I;ii++))
do 

    i=`shcalc $ii*$CORES_PER_NODE`;

    for ((j=1;j<=50;j++))
    do
        tmp1=`shcalc "($j^2*6)"`; 
        #tmp=`shcalc "$i/($j^2*6)"`;
        
        #echo $i $j $tmp1 $tmp;
        #echo $i $j $tmp1 | awk '($1==$3) {print $1, $2}'
        if [ $i -eq $tmp1 ]
        then

            string=''
            string2=''
            for ((k=1;k<=12;k++))
            do  
                NEX_XI=`shcalc "$BASE_VALUE * $k * $j"`
                string2=`echo $NEX_XI $BASE_VALUE | awk ' $1>=64 && ($1 % $2)==0 {print $1}'`
                string=`echo $string $string2`
            done

            echo -e "$i $j\t | $string"
            
        fi
    done
done #| grep -v '\.' | awk '$4==1 {print $1, $2}'

