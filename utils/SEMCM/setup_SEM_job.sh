#!/bin/bash

cur_dir=(`pwd`)

case $1 in 
       ''|-h|--help)
echo " Usage: $0 <Simulation_directory_name> "
exit
;;
esac

dir=$1

#############################################################################
# Defaults

update_src=false
USE_unclean_git=false

USE_MCM=true

jobfile='job_run_SEM3D'
job='both'
job_type='-b'
create_Par_file_type='-s'

set_hdur=true

do_configure_SEM3D=true
do_make_SEM3D=true

# End of defaults
#############################################################################


#############################################################################
# Setup the local directory containing the current run

SETUP_DIR=$cur_dir 

if (! test -d $SETUP_DIR/$dir )
then
    #if test `cd $SEMCM_HOME; git status -s -uno $SEMCM_HOME/src_COMMON/ $SEM_HOME/src/`
    if [ `cd $SEM_HOME/src; git status -s -uno . | wc -l` -ne 0 ] || [ `cd $SEMCM_HOME/src_COMMON; git status -s -uno . | wc -l` -ne 0 ]
    then

        echo ' '
        echo " Local modifications exist in \$SEM_HOME/src or \$SEMCM_HOME/src_COMMON that are not yet committed!"
        read -p " Continue anyway? (y/n) [`truefalse_2_yesno $USE_unclean_git | colrm 2`] " yesno
        USE_unclean_git=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $USE_unclean_git)}`

        if ! $USE_unclean_git
        then
            echo ' '
            echo " Please clean up $SEM_HOME/src manually and then re-run this script."
            echo ' '
            exit
        fi

    fi

  mkdir $SETUP_DIR/$dir
  cp -RL $SEM_HOME/RUNS/RUN_TEMPLATE/* $SETUP_DIR/$dir/
  
  echo `cd $SEMCM_HOME; git log | head -1; cd -` | grep commit | awk '{print $1,$2}' > $dir/src/commit_ID_of_local_src.txt

  if $USE_unclean_git
  then
      echo ' with additional uncommitted modifications!' >> $dir/src/commit_ID_of_local_src.txt
  fi

  for li in $SEM_HOME/DATA/*
  do
    if test -L $li
    then
      ln -s $li $SETUP_DIR/$dir/DATA/`basename $li`
    fi
  done

else
    echo ' '
    read -p " Do you want to update the directory $dir/src and synchronize with $SEM_HOME/src? (y/n) [`truefalse_2_yesno $update_src | colrm 2`] " yesno
    update_src=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $update_src)}`

    if $update_src
    then

        #if test `cd $SEMCM_HOME; git status -s -uno $SEMCM_HOME/src_COMMON/ $SEM_HOME/src/`
        if [ `cd $SEMCM_HOME; git status -s -uno | wc -l` -ne 0 ]
        then

            echo ' '
            read -p " The directory $SEM_HOME/src contains modifications that are not yet committed/pushed! Continue anyway? (y/n) [`truefalse_2_yesno $USE_unclean_git | colrm 2`] " yesno
            USE_unclean_git=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $USE_unclean_git)}`

            if ! $USE_unclean_git
            then
                echo ' '
                echo " Please clean up $SEM_HOME/src manually and then re-run this script."
                echo ' '
                exit
            fi

        fi

        if test "`$SEMCM_UTILS/shell_scripts/compare_dirs.sh $dir/src $SEM_HOME/src "Only in $dir/src" | grep -v commit_ID_of_local_src`"
        then

            echo ' '
            echo " The directory $dir/src contains local modifications!"
            echo " Please synchronize $dir/src and $SEM_HOME/src manually and then re-run this script."
            echo ' '
            exit

        else
            rm -R $dir/src
            cp -RL $SEM_HOME/RUNS/RUN_TEMPLATE/src $dir/
            echo `cd $SEMCM_HOME; git log | head -1; cd -` | grep commit | awk '{print $1,$2}' > $dir/src/commit_ID_of_local_src.txt
            if $USE_unclean_git
            then
                echo ' with additional uncommitted modifications!' >> $dir/src/commit_ID_of_local_src.txt
            fi
        fi
    fi

# Directory DATA is not a link any more now
#  if (! test -L $SETUP_DIR/$dir/DATA )
#  then
#    ln -s $SEM_HOME/DATA $SETUP_DIR/$dir/DATA
#  fi
fi

if ( test -L $SEM_HOME/RUNS/$dir )
then
	rm $SEM_HOME/RUNS/$dir
fi
ln -sf `pwd $SETUP_DIR/$dir` $SEM_HOME/RUNS/

#cd $SEM_HOME/RUNS/$dir
cd $SETUP_DIR/$dir

dir_name=`basename $PWD`

# Make sure that the input, output and visualization directories exist
mkdir -p INPUT_FILES # for MCM.in, etc.
mkdir -p OUTPUT_FILES
mkdir -p Visualization

#cp Makefile_$SEM_MACHINE Makefile

# End of directory setup
#############################################################################

#############################################################################
# Begin query for user input

echo ' '
echo '*********************************************************************************'
echo '*********************************************************************************'
echo ' '
echo '                         *** SETUP-SCRIPT for SEM3D jobs ***                     '
echo ' '
echo '                      (default values are given in brackets [])                  '
echo ' '
echo '*********************************************************************************'


# First get information on the model to decide wheter we need to call create_MCM_Par_file.sh

echo ' '
read -p " Do you want to run SEM3D for a mantle convection model (MCM)?          (y/n) [`truefalse_2_yesno $USE_MCM | colrm 2`] " yesno
USE_MCM=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $USE_MCM)}`

if $USE_MCM
then
    # old version
    #$SEM_HOME/utils/SEMCM/create_MCM_Par_file.sh `$SEM_HOME/utils/SEMCM/get_SEM_Par_file_value.sh MODEL`
    # new version
    called_from_script=true
    $SEMCM_UTILS/shell_scripts/create_MCM_Par_file.sh $called_from_script
fi

# Now get general information on the run
# LE LE
echo ' '
read -p " Please specify the job                               (mesher/solver/both) [$job] " input
job=${input:-$job}
if [ $job != "both" -a $job != "mesher" -a $job != "solver" ]
then 
   echo "   *** Not a valid input for job! ***"
   exit
fi

echo ' '
read -p " Please specify the job_type              (--inter-active/-i/--batch-job/-b) [$job_type] " input
job_type=${input:-$job_type}
if [ $job_type != "-b" -a $job_type != "-i" -a $job_type != "--batch-job" -a $job_type != "--inter-active" ]
then 
   echo "   *** Not a valid input for job_type! ***"
   exit
fi

echo ' '
read -p " Please specify, which version of MPI should be used            (IBM/INTEL) [$MPI_VERSION] " input
MPI_VERSION_IN=${input:-$MPI_VERSION}
export MPI_VERSION=$MPI_VERSION_IN
source $SEMCM_SETUP/setup_MPI.sh

# LE end


case $job in
      mesher) executable=xmeshfem3D
		;;
      solver) executable=xspecfem3D
		;;
      both)   executable=xmeshfem3D
		;;
esac



echo ' '
read -p " Please specify the create_Par_file_type                          (-d/-e/-s) [$create_Par_file_type] " input
create_Par_file_type=${input:-$create_Par_file_type}
if [ $create_Par_file_type != "-s" -a $create_Par_file_type != "-d" -a $create_Par_file_type != "-e" ]
then 
   echo "    *** Not a valid input for create_Par_file_type! ***"
   exit
fi

# Now start script to create the SEM3D Par_file
$SEM_HOME/utils/SEMCM/create_SEM_Par_file.sh $dir_name $create_Par_file_type $USE_MCM


if [ $? -ne 0 ]; then exit; fi

add_event='y'
NCMT=1

while [ $add_event == 'y' ]
do

	#NCMT=$(($NCMT+1)) # now we check how many CMTSOLUTION files do already exist in DATA/
	$SEM_HOME/utils/SEMCM/get_CMTSOLUTION.sh $dir $NCMT # multiple source in one run
	NCMT=`ls DATA/CMTSOLUTION* | wc -l`

  read -p ' Do you want to add another source? [y]/n ' add_event
        case $add_event in '') add_event='y'; esac

done


read -p " Do you want to set the half duration of all sources to 0.0? (y/n) [`truefalse_2_yesno $set_hdur | colrm 2`] " yesno
set_hdur=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $set_hdur)}`

if $set_hdur
then

	for icmt in DATA/CMTSOLUTION*
	do

		vi -e -s -c '4s/[1-9]/0/g' -c 'x' $icmt

	done

	grep 'half duration' DATA/CMTSOLUTION*

fi

$SEM_HOME/utils/SEMCM/get_STATIONS.sh $dir

CMTSOLUTION=`basename $(ls DATA/CMTSOLUTION_* | sed -n 1p)`

## The checking for LOCAL_PATH is now done in check_and_submit.sh
#LOCAL_PATH=`grep LOCAL_PATH DATA/Par_file | sed 's/.*= //'`
#LOCAL_PATH_LINK=$SEM_LOCAL_PATH/$dir 
#
#test -d $LOCAL_PATH_LINK
#if [ $? != 0 ]; then mkdir $LOCAL_PATH_LINK; fi
#ln -sf $LOCAL_PATH_LINK $LOCAL_PATH

## The checking for OUTPUT_FILES_seismograms* is now done in check_and_submit.sh
# from now on, we will store the seismograms always locally in OUTPUT_FILES
# to prevent loosing the results on temporary file systems with watermark deletion 
#test -d OUTPUT_FILES/seismograms_$CMTSOLUTION
#if [ $? != 0 ]; then mkdir -p OUTPUT_FILES/seismograms_$CMTSOLUTION; fi
#
#ln -sf seismograms_$CMTSOLUTION OUTPUT_FILES/seismograms

case $job_type in
        -b|--batch-job)
        #NCHUNKS=(`grep NCHUNKS $I_DIR/Par_file`)
        #np=(`grep NPROC_XI $I_DIR/Par_file`)
        #nproc=$[${np[2]}*${np[2]}*${NCHUNKS[2]}]
	# Now conform with calculation in create_batch_script.sh
	#nproc=`awk '/^NCHUNKS/ || /^NPROC/ {print $3}' DATA/Par_file |
	#	awk 'BEGIN {tmp=1}; {tmp=tmp*$1}; END {print tmp}'`
	nproc=`$SEM_HOME/utils/SEMCM/get_SEM_nproc.sh`

        $SEM_HOME/utils/SEMCM/create_batch_script.sh $jobfile $dir_name $nproc $job # NCMT>1 multiple source in one run
        ;;
esac

$SEM_HOME/utils/SEMCM/check_and_submit.sh $job $job_type $do_configure_SEM3D $do_make_SEM3D $jobfile #$src_version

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
