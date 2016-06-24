#!/bin/bash

cur_dir=(`pwd`)

case $1 in 
       ''|-h|--help)
#echo ' Usage: setup_job dir job_type job tmp_dir'
echo ' Usage: setup_job dir job_type job do_dtam'
exit
;;
esac

dir=$1
job_type=$2
job=$3
tmp=$4
tmp2=$5
#tmp_dir=$4
#multiple=$4

do_dtam=${tmp:='n'}
create_Par_file_type=${tmp2:='-s'}


#case $tmp_dir in
#	'') echo 'Please specify a temporary directory in which to run the job!'
#	exit
#	;;
#esac

jobfile=job_run_SEM3D

I_DIR=DATA

read -p " Please specify, which version of MPI should be used [$MPI_VERSION] " MPI_VERSION_IN
case $MPI_VERSION_IN in '') MPI_VERSION_IN=$MPI_VERSION; esac
export MPI_VERSION=$MPI_VERSION_IN
source $SEMCM_HOME/bash_SETUP/setup_MPI.sh

case $job in
      mesher) executable=xmeshfem3D
		;;
      solver) executable=xspecfem3D
		;;
      both)   executable=xmeshfem3D
		;;
esac

#SETUP_DIR=RUNS # old version
SETUP_DIR=$cur_dir 

echo ' '
echo '             *** SETUP-SCRIPT for SEM3D jobs ***             '

if (! test -d $SETUP_DIR/$dir )
then
  mkdir $SETUP_DIR/$dir
  cp -RL $SEM_HOME/RUNS/RUN_TEMPLATE/* $SETUP_DIR/$dir/
  
  for li in $SEM_HOME/DATA/*
  do
    if test -L $li
    then
      ln -s $li $SETUP_DIR/$dir/DATA/`basename $li`
    fi
  done

  rm -Rf $SETUP_DIR/$dir/.svn
  rm -Rf $SETUP_DIR/$dir/DATA/.svn
  rm -Rf $SETUP_DIR/$dir/OUTPUT_FILES/.svn
  rm -Rf $SETUP_DIR/$dir/Visualization/.svn

else
  if (! test -L $SETUP_DIR/$dir/DATA )
  then
    ln -s $SEM_HOME/DATA $SETUP_DIR/$dir/DATA
  fi
fi

if ( test -L $SEM_HOME/RUNS/$dir )
then
	rm $SEM_HOME/RUNS/$dir
fi
ln -sf $SETUP_DIR/$dir $SEM_HOME/RUNS/

cd $SEM_HOME/RUNS/$dir

#cp Makefile_$SEM_MACHINE Makefile

$SEM_HOME/shell_scripts/create_SEM_Par_file.sh $dir $create_Par_file_type

if [ $? -ne 0 ]; then exit; fi


get_src='y'
NCMT=1

while [ $get_src == 'y' ]
do

	#NCMT=$(($NCMT+1)) # now we check how many CMTSOLUTION files do already exist in DATA/
	$SEM_HOME/shell_scripts/get_CMTSOLUTION.sh $dir $NCMT # multiple source in one run
	NCMT=`ls DATA/CMTSOLUTION* | wc -l`

  read -p ' Do you want to add another source? [y]/n ' get_src
        case $get_src in '') get_src='y'; esac

done


read -p ' Do you want to set the half duration of all sources to 0.0? [y]/n ' set_hdur
      case $set_hdur in '') set_hdur='y'; esac

if [ $set_hdur = y ]
then

	for icmt in DATA/CMTSOLUTION*
	do

		vi -e -s -c '4s/[1-9]/0/g' -c 'x' $icmt

	done

	grep 'half duration' DATA/CMTSOLUTION*

fi

$SEM_HOME/shell_scripts/get_STATIONS.sh $dir

CMTSOLUTION=`basename $(ls DATA/CMTSOLUTION_* | sed -n 1p)`

## The checking for LOCAL_PATH is now done in check_and_submit.sh
#LOCAL_PATH=`grep LOCAL_PATH DATA/Par_file | sed 's/.*= //'`
#LOCAL_PATH_LINK=$SEM_LOCAL_PATH/$dir 
#
#test -d $LOCAL_PATH_LINK
#if [ $? != 0 ]; then mkdir $LOCAL_PATH_LINK; fi
#ln -sf $LOCAL_PATH_LINK $LOCAL_PATH

# from now on, we will store the seismograms always locally in OUTPUT_FILES
# to prevent loosing the results on temporary file systems with watermark deletion 
test -d OUTPUT_FILES/seismograms_$CMTSOLUTION
if [ $? != 0 ]; then mkdir OUTPUT_FILES/seismograms_$CMTSOLUTION; fi

ln -sf seismograms_$CMTSOLUTION OUTPUT_FILES/seismograms

case $job_type in
        -b|--batch-job)
        #NCHUNKS=(`grep NCHUNKS $I_DIR/Par_file`)
        #np=(`grep NPROC_XI $I_DIR/Par_file`)
        #nproc=$[${np[2]}*${np[2]}*${NCHUNKS[2]}]
	# Now conform with calculation in create_batch_script.sh
	#nproc=`awk '/^NCHUNKS/ || /^NPROC/ {print $3}' DATA/Par_file |
	#	awk 'BEGIN {tmp=1}; {tmp=tmp*$1}; END {print tmp}'`
	nproc=`$SEM_HOME/shell_scripts/get_SEM_nproc.sh`

        $SEM_HOME/shell_scripts/create_batch_script.sh $jobfile $dir $nproc $job $NCMT $do_dtam # NCMT>1 multiple source in one run
        ;;
esac

$SEM_HOME/shell_scripts/check_and_submit.sh $job $job_type 'y' 'y' $jobfile #$src_version

#make -j 15 $executable
#make $executable
#
#if [ $? != 0 ]
#then
#	# retry one more time without -j option
#	make $executable
#fi
#
#if [ $? != 0 ]
#then
#
#echo ''
#echo ' *** Compilation of '$executable' was not successful! *** '
#
#exit
#
#fi

cd $cur_dir
