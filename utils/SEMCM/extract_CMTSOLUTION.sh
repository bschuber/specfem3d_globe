#!/bin/bash

function extract_CMTSOLUTION {

if ! test -d CMT_tmp; then mkdir CMT_tmp; fi

echo ''
echo ' *** Getting CMT Solutions for following criteria *** '

echo ''
grep -A 4 'Start date' $1

vi -e -s -c '/End of events/,$d' -c 'wq' $1

nr_line=(`wc -l $1`)

nr_loop=$[ $[$nr_line-23]/14 ]

flag=n

if [ $nr_loop -gt 10 ]
then

echo ''
echo ' *** Found '$nr_loop ' events! *** '

echo ''
#read -p ' Want to narrow Your search? Otherwise continue!      [n] ' flag
#      case $flag in '') flag=n; esac  
flag=`ask_user_LOGICAL " Want to narrow Your search? Otherwise continue! " false `

elif [ $nr_loop -eq 0 ]
then

echo ''
echo ' *** NO EVENTS FOUND! Use different searching criteria! *** '
flag=y

fi

if [ $flag != y ]
then

i=0

while [ $i -lt $nr_loop ]
do

sline=$[$i*14+24]
eline=$[$sline+12]


sed_cmd='sed -n '$sline,$eline'p $1 > CMT_tmp/CMTSOLUTION_'$i

eval $sed_cmd

i=$[$i+1]
done

echo ''
echo ' *** Following '$nr_loop' events have been found: '


i=0

while [ $i -lt $nr_loop ]
do

echo ''
echo 'CMTSOLUTION '$i ':'
cat CMT_tmp/CMTSOLUTION_$i

i=$[$i+1]
done

#echo ''
#read -p ' Give number of event you want to use! -1 if none     [0] ' ev_nr
#      case $ev_nr in '') ev_nr=0; esac
ev_nr=`ask_user_NUM-CHAR " Give number of event you want to use! -1 if none " 0`
      case $ev_nr in -1) return -1; esac

#echo ''
#read -p ' Please specify a name for the chosen CMTSOLUTION   [new] ' cmt_name
#      case $cmt_name in '') cmt_name=new; esac
cmt_name=`ask_user_NUM-CHAR " Please specify a name for the chosen CMTSOLUTION " new`

if test -f $SEM_HOME/DATA_SEMCM/CMT_DATABASE/CMTSOLUTION_$cmt_name
then
echo ''
echo ' A file called CMTSOLUTION_'$cmt_name' already exist! '
#echo ''
#read -p '    ' cmt_name
cmt_name=`ask_user_NUM-CHAR " Please specify another name for the chosen CMTSOLUTION " `
fi


cp CMT_tmp/CMTSOLUTION_$ev_nr DATA/CMTSOLUTION_$cmt_name
cp DATA/CMTSOLUTION_$cmt_name DATA/CMTSOLUTION
cp DATA/CMTSOLUTION_$cmt_name $SEM_HOME/DATA_SEMCM/CMT_DATABASE

svn add $SEM_HOME/DATA_SEMCM/CMT_DATABASE/CMTSOLUTION_$cmt_name

echo ''
echo ' *** Created CMTSOLUTION_'$cmt_name' in '$SEM_HOME'/DATA_SEMCM/CMT_DATABASE *** '
echo ''
echo ' *** and copied it to DATA/CMTSOLUTION!                         *** '

rm -R CMT_tmp

#finished=0

return 0

else

#finished=1

return -1

#exit

fi
}

extract_CMTSOLUTION $1
