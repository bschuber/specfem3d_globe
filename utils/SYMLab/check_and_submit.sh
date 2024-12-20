#!/bin/bash

#source ~/.bashrc
source $SYMLAB_UTILS/scripts/bash_calculator.sh

job="$1"
job_type="$2"
tmp="$3"
tmp2="$4"
tmp3="$5"
#src_version=$3

do_config=${tmp:=true}
do_compile=${tmp2:=true}

#echo $do_compile

jobfile=${tmp3:='job_run_SEM3D'}

BINDIR="./${STD_BDIR}"

CHECK_INPUT_LOG=${STD_LOGDIR}/check_input.log

NPROC=$( $SEM3D_HOME/utils/SYMLab/get_SEM_nproc.sh )

MACHINE_FILE=

cur_dir=$( pwd -P )

# take parameters from batch script
CATALOG=$( grep "CATALOG=" ${jobfile} | sed "s/.*=//" ) 
SUB_RUN=$( grep "SUB_RUN=" ${jobfile} | sed "s/.*=//" )
RUN_TYPE=$( grep "RUN_TYPE=" ${jobfile} | sed "s/.*=//" )

# check if catalog exists
if [ ! "${CATALOG}" = "false" ] && [ ! -f "${CATALOG}" ]
then 
    echo " ERROR: No CMT files found in ./DATA/ "
    echo ''
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo ''
    exit
fi


# get CMT filenames to array
shopt -s nullglob
CMT_files=(DATA/CMTSOLUTION_*)
declare -a CMT_NAMES

for ((i=0; i<${#CMT_files[@]}; i++))
do
  CMT_NAMES[${i}]=$( basename "${CMT_files[${i}]}" )
done

# check that the CMT files are plausible 
if [[ "${#CMT_files[@]}" = 0 ]]
then 
    echo " ERROR: No CMT files found in ./DATA/ "
    echo ''
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo ''
    exit
fi

# Make sure standard directories exist
mkdir -p $STD_ODIR
mkdir -p $STD_LOGDIR

case $job_type in --inter-active) job_type=-i;esac
case $job_type in --batch-job) job_type=-b;esac

if [ x$job_type == x-b ]
then
    if ! test -s $jobfile
    then
        echo " ERROR: Job file $jobfile does not exist! "
        stop 
    fi

    do_ACTA=$( grep 'export DO_ACTA' $jobfile | sed -s 's/.*=//' )
    ACTA_INPUT_EX=$ACTA_HOME/$STD_IDIR/run_ACTA-Py.in.default
    ACTA_INPUT=$STD_IDIR/run_ACTA-Py.in
    ACTA_window_df=$ACTA_HOME/$STD_IDIR/window_selection_config.ini.default
    ACTA_window=$ACTA_HOME/$STD_IDIR/window_selection_config.ini


elif [ x$job_type == x-i ]
then
    if [ x$MACHINE == x$MACHINE_SUPERMUC ] && [ x$MACHINE == x$MACHINE_TETHYS_2G ]
    then
        echo " ERROR: Cannot run interactive jobs on $MACHINE "
        echo ''
        echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
        echo ''
        exit
    else
        MACHINE_FILE=`ask_user_NUM-CHAR " Please give the machine-file specifying the hosts to be used for the run " $MACHINE_FILE`
    fi
fi


if [ x$MACHINE == x$MACHINE_SUPERMUC ] || [ x$MACHINE == x$MACHINE_TETHYS_2G ]
then
    #jobname=`grep -m 1 job_name $jobfile | awk '{print $4}'`
    jobname=$( grep -m 1 'SBATCH --job-name' $jobfile | sed -s "s/.*=//" )
    
#    if [ $jobtype == MPICH ]
#    then
#      export MPI_VERSION=INTEL
#    else
#      export MPI_VERSION=IBM
#    fi
else
    jobname=$(basename `pwd`)
fi

source $SYMLAB_SU_SCRIPTS/set_MPIRUN_NPROC.sh $NPROC $MACHINE_FILE
source $SYMLAB_SU_ADDONS/setup_ASDF.sh

echo MPI command = $MPIRUN_NPROC

case $job in
      mesher) executable=xmeshfem3D
    ;;
      solver) executable=xspecfem3D
    ;;
      both)   executable=xmeshfem3D
    ;;
esac

I_DIR=DATA

if ! test -d $I_DIR
then
    echo " ERROR: Directory $I_DIR is missing! "
    echo ''
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo ''
    exit
fi

export stat=0

NUMBER_SIM_RUNS=$( ${SEM3D_HOME}/utils/SYMLab/get_SEM_Par_file_value.sh NUMBER_OF_SIMULTANEOUS_RUNS )

# check that DATA/STATIONS exists
if [ ! -f "DATA/STATIONS" ]
then
    echo " ERROR: DATA/STATIONS is missing! "
    echo ''
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo ''
    exit
fi

# create directories for simultaneous runs if necessary
if [ "$NUMBER_SIM_RUNS" -gt 1 ] 
then
    #echo " Check for runXXXX directories for simultaneous runs..."
    #echo ''
    dist_runs=( $( seq -f "%04g" 1 ${NUMBER_SIM_RUNS} ) )
    for i in "${dist_runs[@]}"
    do
        mkdir -p "run${i}"
        #if [ "$i" == "0001" ]; then cp -av "DATABASES_MPI" "run0001/DATABASES_MPI"; fi
        mkdir -p "run${i}/DATA"
        mkdir -p "run${i}/OUTPUT" 
        
        # check that STATIONS file is consistent with subdirectories
        if [[ -f "run${i}/DATA/STATIONS" ]] && \
              [ -n "$( cmp "DATA/STATIONS" "run${i}/DATA/STATIONS" )" ]
        then
            echo " ERROR: STATIONS file is not consistent "
            echo "        between root directory and runXXXX subdirs, "
            echo "        please make sure STATIONS file is correct and  "
            echo "        change or delete \"run${i}/DATA/STATIONS\"! "
	    echo ''
            echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
	    echo ''
	    exit  
        
	# copy STATIONS file to run dirs
        elif [ ! -f "run${i}/DATA/STATIONS" ]
        then 
            cp DATA/STATIONS "run${i}/DATA/STATIONS"   
        fi
    done
fi

LOCAL_PATH=$( grep "LOCAL_PATH" "DATA/Par_file" | sed 's/.*= //' )

if [ ! x$MACHINE == x$MACHINE_TETHYS_2G ]
then
    if ! [ $SEM_LOCAL_PATH ]
    then
        export SEM_LOCAL_PATH=`ask_user_NUM-CHAR " Please specify the path where to store the files from the mesher! " $SEM_LOCAL_PATH`
     fi

     LOCAL_PATH_LINK="${SEM_LOCAL_PATH}/${jobname}"
     
     # if subrun and only solver, try to reuse the mesh from main run directory 
     if [ "$SUB_RUN" == "true" ] && [ "$job" == "solver" ]
     then 
         cp -P "../${LOCAL_PATH}" "${cur_dir}" 
     else

	 # this is the usual way to create the mesh directory   
         mkdir -p "$LOCAL_PATH_LINK"
         rm -f "$LOCAL_PATH"
         ln -s "$LOCAL_PATH_LINK" "$LOCAL_PATH"
     fi
     
     echo " Files for the mesher saved at: LOCAL_PATH_LINK= $LOCAL_PATH_LINK "
     echo ''
fi

MODEL=$( ${SEM3D_HOME}/utils/SYMLab/get_SEM_Par_file_value.sh MODEL )

if [ x${MODEL:0:3} == xMCM ]
then
    if ! test -d INPUT
    then
        echo ''
        echo ' You are trying to run SEM3D for a MCM, but directory INPUT is missing!'
        echo ''
        echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
        echo ''
        exit
    fi
    if ! test -s INPUT/SYM.in
    then
        echo ''
        echo ' You are trying to run SEM3D for a MCM, but input file INPUT/SYM.in is missing!'
        echo ''
        echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
        echo ''
        exit
    fi
fi



# make sure that CMTSOLUTION files are correct
NCMT=0
# count for simultaneous run directories 
i=0


for CMTs in "${CMT_files[@]}"
do
  NCMT=$(( $NCMT+1 ))
  CMTSOLUTION=$( basename "$CMTs" )

  #hdur=`sed -n 4p DATA/$CMTSOLUTION | awk '{print $3}'`

  ## BS BS 13.06.2016: We do not check DATA/CMTSOLUTION in check_input.f90 any more
  ## If these tests are necessary, they can be done from within this script
  NLINES_PER_CMTSOLUTION=`grep NLINES_PER_CMTSOLUTION_SOURCE setup/constants.h.in | sed 's/.* = //'`
  NLINES_CMTSOLUTION=`wc -l $CMTs | awk '{print $1}'`
  hdur=`grep 'half duration:' $CMTs | awk '{print $3}' | sort -n | head -1`
  t_cmt=`grep 'time shift:' $CMTs | awk '{print $3}' | sort -n | head -1`
  
  if [ $NLINES_PER_CMTSOLUTION != $NLINES_CMTSOLUTION ]
  then
    if [ `isequal $t_cmt 0.0` != 0 ]
    then
      echo ""
      echo "*** One t_cmt must be zero, others positive!      ***"
      echo "*** Please edit and correct DATA/CMTSOLUTION!     ***"
      #read -p "*** Please enter the editor command to use! " edit_cmd
      edit_cmd=`ask_user_NUM-CHAR " *** Please enter the editor command to use! " vi`
      echo ""
      $edit_cmd $CMTs #DATA/CMTSOLUTION
    fi
  else
    if [ `isequal $hdur 0.0` != 0 ]
    then
      MOVIE_S=`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh MOVIE_SURFACE`
      MOVIE_V=`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh MOVIE_VOLUME`
  
      if [ x$MOVIE_S == x.false. ] && [ x$MOVIE_V == x.false. ]
      then
  
        echo ""
        echo "*** Half duration is not 0.0, but MOVIE_* = .false."
        echo "*** Maybe better change half duration to 0.0    ***"
        #flag_check=
        #read -p "Is the value of hdur=$hdur in $CMTs ok? [y] " flag_check
        #flag=$flag_check
        #case $flag_check in '') flag=y; ;; esac
        flag=`ask_user_LOGICAL " Is the value of hdur=$hdur in $CMTs ok? " true`
      
        if $flag
        then
          echo ""
          echo "*** Leaving hdur as is in DATA/CMTSOLUTION! ***"
          echo ""
        else
          #echo ""
          #read -p " Please give new value for hdur! [0.0000] " hdur_new
          #case $hdur_new in '') hdur_new='0.0000'; ;; esac
          hdur_new=`ask_user_NUM-CHAR " Please give new value for hdur! " 0.0000`
          vi -e -s -c "4s/:.*/:   $hdur_new/" -c 'x' $CMTs #DATA/$CMTSOLUTION
          echo ""
          #echo ""
          #echo "*** Please edit and correct DATA/CMTSOLUTION!     ***"
          #read -p "*** Please enter the editor command to use! " edit_cmd
          #echo ""
          #$edit_cmd DATA/CMTSOLUTION
          hdur=`grep 'half duration:' $CMTs`
          echo ""
          echo "*** New value of hdur is $hdur! ***"
          echo ""
        fi
  
      fi
    fi
  fi


  EV_NAME=$( grep 'event name' $CMTs | awk '{print $3}' )

  if [ x`$SEM3D_HOME/utils/SYMLab/check_SEM_generate_seismo_subdir.sh` == x.true. ]
  then
    mkdir -p OUTPUT/seismograms_$EV_NAME
    for ((j=0;j<$NPROC;j++))
    do
      mkdir -p OUTPUT/seismograms_$EV_NAME/proc_`printf %06i $j`
    done
  fi


  # 15.04.2010: Now we enforce a new link all the time as it is possible to use
  # different CMTSOLUTION files for the same model and mesh
  if [ $NCMT -eq 1 ]
  then
    cd DATA
    rm -f CMTSOLUTION
    ln -s "${CMTSOLUTION}" CMTSOLUTION 
    cd - > /dev/null
  
    if [ x`$SEM3D_HOME/utils/SYMLab/check_SEM_generate_seismo_subdir.sh` == x.true. ]
    then
      rm -f OUTPUT/seismograms
      ln -sv seismograms_$EV_NAME OUTPUT/seismograms
    fi
  fi

  if [ "$NUMBER_SIM_RUNS" -gt 1 ]
  then 
      #if [ ! "$RUN_3D1D" == "true" ]
      #then
          echo "${i}" 
          echo "'ln -sf "${cur_dir}/DATA/${CMTSOLUTION}" "run${dist_runs[${i}]}/DATA/CMTSOLUTION"'" 
          ln -sf "${cur_dir}/DATA/${CMTSOLUTION}" "run${dist_runs[${i}]}/DATA/CMTSOLUTION"
          i=$((i+=1)); if [[ "$i" -ge "$NUMBER_SIM_RUNS" ]]; then i=0; fi
      #fi
  fi

done # NCMT


if ! test -d Visualization
then
  echo ' Directory "Visualization" does not exist! '
  #read -p ' Do you want to create it?                          [y] ' flag
  #case $flag in '') flag=y; esac
  flag=`ask_user_LOGICAL " Do you want to create it? " true`

  if $flag
  then 
    export stat=1; 
  else
    mkdir Visualization
  fi
fi

unset edit_cmd
if [ x$do_ACTA == xy ]
then
    if [ ! -s "$ACTA_window" ]
    then
        cp $ACTA_window_df $ACTA_window
        echo ''
        echo "*** Copied $ACTA_window_df to $ACTA_window! ***"
        echo ''
    fi
    #$SEM3D_HOME/utils/SYMLab/setup_ACTA-Py.sh
    if [ ! -s "$ACTA_INPUT" ]
    then
        cp $ACTA_INPUT_EX $ACTA_INPUT

        echo ""
        echo "*** Copied $ACTA_INPUT_EX to $ACTA_INPUT! ***"
        echo ""
        echo "*** Please edit the new local input file $ACTA_INPUT! ***"
        echo ""
        edit_cmd=`ask_user_NUM-CHAR " Please enter the editor command to use! " vi`
    else
        echo ""
        echo " Local input file $ACTA_INPUT already exists!"
	edit_cmd=$( ask_user_NUM-CHAR " Do you want to edit it? \
	                              (specify editor to use; leave empty for 'no') ")
        echo $edit_cmd
    fi


  #echo "*** Please edit the file $ACTA_INPUT!     ***"
  #read -p "*** Please enter the editor command to use! " edit_cmd
  #echo ""
  if ! [ x${edit_cmd} = x ]
  then
      $edit_cmd $ACTA_INPUT
      if [ $? -ne 0 ]
      then
        export stat=1
      fi
  fi

fi

if [ $stat -eq 1 ]
then
echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
exit
fi



if $do_config
then
    #if [ x`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh MODEL` == xMCM ]
    if [ x$MODEL == xMCM ]
    then
        MCM_conf="--with-mcm MCM_LIBS=$MCMLIB MCM_FCFLAGS=$MCMINC"
    else
        MCM_conf=""
    fi

    if [ x`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_ASDF` == x.true. ]
    then
      #ASDF_conf="--with-asdf ASDF_LIBS='$ASDF_LIBS $HDF5_LDFLAGS' FCFLAGS=$HDF5_FCFLAGS"
      export ASDF_LIBS="$ASDF_LIB $HDF5_LDFLAGS" # Do this to avoid problems in configure with second variable
      ASDF_conf="--with-asdf FCFLAGS="$HDF5_FCFLAGS
      #ASDF_conf="--with-asdf ASDF_LIBS="$ASDF_LIBS" ASDF_FCFLAGS=$HDF5_FCFLAGS"
      #echo $ASDF_conf
    else
      ASDF_conf=""
    fi

 
    if [ x$MACHINE == x$MACHINE_TETHYS_2G ]
    then

      echo "./configure FC=$SEM_FC CC=$SEM_CC MPIFC=$SEM_MPIFC $MCM_conf $ASDF_conf LOCAL_PATH_IS_ALSO_GLOBAL=false"

      ./configure FC=$SEM_FC CC=$SEM_CC MPIFC=$SEM_MPIFC $MCM_conf $ASDF_conf LOCAL_PATH_IS_ALSO_GLOBAL=false

    else   

      echo "./configure FC=$SEM_FC CC=$SEM_CC MPIFC=$SEM_MPIFC $MCM_conf $ASDF_conf"
     
      ./configure FC=$SEM_FC CC=$SEM_CC MPIFC=$SEM_MPIFC $MCM_conf $ASDF_conf

    fi   

fi

if [ x$MACHINE == x$MACHINE_SUPERMUC ] || [ x$MACHINE == x$MACHINE_TETHYS_2G ]
then
    #if [ x$MPI_VERSION == xIBM ]
    #then
    #    ersetzt_in setup/constants.h 'NREC_SUBSET_MAX = .*' 'NREC_SUBSET_MAX = 200'
    if [ x$MPI_VERSION == xINTEL ]
    then
        ersetzt_in setup/constants.h 'NREC_SUBSET_MAX = .*' 'NREC_SUBSET_MAX = 1000'
    fi
fi

this_path=(`pwd`)
if $do_compile
then 

  # Test whether we need the SYM library and whether it exists. 
  if [ x$MODEL == xMCM ]
  then
    cd $SYMLAB_LIBDIR
    echo ''
    if ! test -s $SYMLIB
    then 
        echo '# SYM library does not yet exist -> we need to compile it...' 
    fi
    echo "# Compile '$SYMLIB' ..."
    make realclean 
    make shlib
    echo ''
    cd - > /dev/null
  fi

  make realclean
  make $executable
  if [ $? -ne 0 ]
  then
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo " *** Unable to compile $executable *** " 
    exit
  fi

  if [ x$job == xboth ]
  then
    make xspecfem3D
    if [ $? != 0 ]
    then
      echo ''
      echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
      echo " *** Unable to compile xspecfem3D *** " 
      exit
    else
      cd $this_path
    fi
  fi

  make xcheck_input
  if [ $? -ne 0 ]
  then
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo " *** Unable to compile xcheck_input *** " 
    exit
  fi

else # do_compile == false

  if ! test -x $BINDIR/$executable
  then
    make $executable
    if [ $? -ne 0 ]
    then
      echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
      echo " *** Unable to compile $executable *** " 
      exit
    fi
  fi

  if [ x$job == xboth ]
  then
    if ! test -x $BINDIR/xspecfem3D
    then
      make xspecfem3D
      if [ $? -ne 0 ]
      then
        echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
        echo " *** Unable to compile xspecfem3D *** " 
        exit
      else
        cd $this_path
      fi
    fi
  fi

  if ! test -x $BINDIR/xcheck_input
  then
    make xcheck_input
    if [ $? -ne 0 ]
    then
      echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
      echo " *** Unable to compile xcheck_input *** " 
      exit
    fi
  fi

fi

if [ x$MACHINE == x$MACHINE_SUPERMUC ] || [ x$MACHINE == x$MACHINE_TETHYS_2G ]
then
    #poe $BINDIR/xcheck_input  > $CHECK_INPUT_LOG #2> /dev/null
    $BINDIR/xcheck_input  > $CHECK_INPUT_LOG #2> /dev/null
    rm -Rf fort.42
else
    $BINDIR/xcheck_input  > $CHECK_INPUT_LOG #2> /dev/null
    rm -Rf fort.42
fi

nproc_check_input=`grep 'MPI processes' $CHECK_INPUT_LOG | awk '{print $3}'`

success=(`grep -o SUCCESFUL $CHECK_INPUT_LOG`)

if [ $? != 0 ]
then
  echo ' '
  echo '             *** CHECK_RUN was not succesful !!! ***              '
  echo ' '
  echo '             *** Job has not been submitted  !!! ***              '
  echo ' '
  exit
fi

nproc=`$SEM3D_HOME/utils/SYMLab/get_SEM_nproc.sh`

if [ $nproc_check_input -ne $nproc ]
then
  echo ''
  echo " NPROC in Par_file and $CHECK_INPUT_LOG are not the same "
  echo ''
  echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
  echo ''
  exit
fi


case $job_type in
-i|--inter-active)

  echo ''
  echo Calling: $MPIRUN_NPROC $BINDIR/$executable
  echo ''
  echo '             *** JOB "'$jobname ' ' $job '" started   ***           ' 
  echo ''

  $MPIRUN_NPROC $BINDIR/$executable

;;
-b|--batch-job)

  if [ x$MACHINE = x$MACHINE_SUPERMUC ] || [ x$MACHINE = x$MACHINE_TETHYS_2G ]
  then
          nproc_batch=$( grep -m 1 'SBATCH --ntasks' $jobfile | sed -s "s/.*=//" )
          num_nodes=$( grep -m 1 'SBATCH --nodes' $jobfile | sed -s "s/.*=//" )
  else
    nproc_batch=$( grep "$MPIRUN_NPROC" "$jobfile" )
  fi

  if [ "$nproc_batch" -ne "$(( $nproc * $NUMBER_SIM_RUNS ))" ] && [ "$job" = "both" ]
  then
    echo ''
    echo ' NPROC in Par_file and job_SEM_'$job' are not the same '
    echo ''
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo ''
    exit
  fi

  if [ x$MACHINE = x$MACHINE_SUPERMUC ] || [ x$MACHINE = x$MACHINE_TETHYS_2G ]
  then
    mod=`awk 'BEGIN {print '$nproc_batch'%'$num_nodes'}'`
    if [ $mod -ne 0 ]
    then
      nproc_max_num_nodes=`awk 'BEGIN {print '$num_nodes'*'$CORES_PER_NODE'}'`
      diff_nproc=`awk 'BEGIN {print '$nproc_max_num_nodes'-'$nproc_batch'}'`
      if [ $diff_nproc -ge $CORES_PER_NODE ]
      then
              echo ''
              echo ' Number of nodes requested in job_SEM_'$job' is too large for required number of processes'
              echo ''
              echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
              echo ''
              exit
      fi
    fi
  fi

  if [ x$MACHINE == x$MACHINE_SUPERMUC ] || [ x$MACHINE == x$MACHINE_TETHYS_2G ]
  then
    submit_cmd=sbatch #llsubmit
  else
    submit_cmd='tbd' #qsub
  fi
  
  $submit_cmd $jobfile
  
  if [ $? -eq 0 ]
  then
    echo ' '
      echo '             *** JOB "'$jobname $job'" submitted ***           ' 
      echo ' '


     
      ### check that catalog exists and make correct entries
      if [ ! "$CATALOG" = "false" ] && [ ! -z "$CATALOG" ]
      then

          # important to check that status includes the directory of the run's CMT files
          for CF in "${CMT_NAMES[@]}"
          do 
	      CMT_stat=$( grep -A7 "$CF" "$CATALOG" | grep "^directory" | sed -s "s/directory.*= //" ) 
	      if [ ! -d "${CMT_stat% *}" ]
	      then 
		  echo "  Catalog entry for ${CF} has no status that indicates its run directory"
		  echo "  Do not let this happen, run again "
		  exit 
	      fi 
          done

          ### mark job as submitted and queuing
          printf -v "CMT_NAMES" '%s,' "${CMT_NAMES[@]}"
          python ${SEM3D_HOME}/utils/SYMLab/handle_event_catalog.py --file "${CATALOG}" \
                 --usage "update_catalog_submitted" --status "${RUN_TYPE}" --cmts "${CMT_NAMES%,}"
      fi



  else
      echo ' '
          echo '             *** JOB HAS NOT BEEN SUBMITTED! *** ' 
      echo ' '
  fi
;;
esac


