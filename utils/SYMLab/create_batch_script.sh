#!/bin/bash

JOBFILE=$1

jobname=$2

nproc=$3

job=$4

#NCMT=$5

#do_ACTA=$5

CATALOG="$5"

SUB_RUN="$6"

RUN_TYPE="$7"
#

projectID=${8:-pn25xe}

do_ACTA_default=n

duration_default=48 # default

BINDIR=./bin

MAIL=$SEM_MAIL

if ! test -n $MAIL
then
echo ''
  #read -p " Give e-mail address for job notification " MAIL
  MAIL=`ask_user_NUM-CHAR " Give e-mail address for job notification " `
fi

echo ''
  #read -p " Give approximated duration of batch job (hours)   [$duration_default] " duration
  #      case $duration in '') duration=$duration_default; esac
  duration=$( ask_user_NUM-CHAR " Give approximated duration of batch job (hours) " $duration_default )
  LC_NUMERIC=C # make sure that decimals are always x.x instead of x,x
  printf -v check_duration %.0f "$duration"

  if [ "$check_duration" -gt 48 ]
  then
echo ''
  #read -p " Duration cannot be greater than 48 h           [$duration_default] " duration
  #      case $duration in '') duration=$duration_default; esac
  duration=`ask_user_NUM-CHAR " Duration cannot be greater than 48 h " $duration_default`
#    if [ $duration -gt 48 ]
#    then
#echo ''
#    echo ' *** Duration not valid! NO batch script created! *** '
#    exit
#    fi
  fi

# convert duration to something slurm can use
secs=$( printf "%.0f" $( awk -v duration="${duration}" 'BEGIN{secs=duration*3600; print secs;}' ))
jobtime=$( printf '%02d:%02d:%02d\n' $((secs/3600)) $((secs%3600/60)) $((secs%60)) )

# Check if we need to run ACTA-Py at the end of the job
ACTA_JOBFILE=$ACTA_HOME/utils/run_ACTA-Py.sh

echo ''
#read -p " Do you wish to run ACTA-Py at the end of the simulation [$do_ACTA_default] " do_ACTA
#        case $do_ACTA in '') do_ACTA=$do_ACTA_default; esac
do_ACTA=`ask_user_NUM-CHAR " Do you wish to run ACTA-Py at the end of the simulation " $do_ACTA_default`

#if [ x$do_ACTA == xy ]
#then
# ln -sf $ACTA_JOBFILE .
# ACTA_JF_LOCAL=`basename $ACTA_JOBFILE`
#else
#  do_ACTA='n'
#fi
ACTA_JF_LOCAL=$ACTA_JOBFILE

# required for writing to batch script
if [ ! "$SUB_RUN" = "true" ]
then 
    SUB_RUN="false"
fi

nproc2="$nproc"
NUMBER_SIM_RUNS=$( ${SEM3D_HOME}/utils/SYMLab/get_SEM_Par_file_value.sh NUMBER_OF_SIMULTANEOUS_RUNS )
nproc=$(( "$nproc"*"$NUMBER_SIM_RUNS" ))

if [ x$MACHINE == x$MACHINE_GEO ]
then

    echo '' > /dev/null

elif [ x$MACHINE == x$MACHINE_SUPERMUC ]
then

    mod=`awk 'BEGIN {print '$nproc'%'$CORES_PER_NODE'}'`
    if [ $mod -eq 0 ]
    then
        num_nodes=`awk 'BEGIN {print int('$nproc'/'$CORES_PER_NODE')}'`
    else
        num_nodes=`awk 'BEGIN {print int('$nproc'/'$CORES_PER_NODE')+1}'`
    fi

    # SuperMUC-NG
    if [ $num_nodes -le 16 ]
    then
	if [ 1 -eq $(awk 'BEGIN{ print "'$duration'"<"0.5" }') ]
        then
            class='test'
        else
            class='micro'
        fi
    elif [ $num_nodes -le 768 ]
    then
        class='general'
    else
        class='large'
    fi

    echo "#!/bin/bash"                                                               > $JOBFILE
    
    echo '# Job Name and Files (also -J|--job-name)'                                >> $JOBFILE
    echo "#SBATCH --job-name=$jobname"                                              >> $JOBFILE
    echo '# Output and error (also --output, --error):'                             >> $JOBFILE
    echo "#SBATCH -o $STD_LOGDIR/%x.%j.out"                                         >> $JOBFILE
    echo "#SBATCH -e $STD_LOGDIR/%x.%j.err"                                         >> $JOBFILE
    echo '# Initial working directory (also --chdir):'                              >> $JOBFILE
    echo '#SBATCH -D ./'                                                            >> $JOBFILE
    echo '# Notification and type'                                                  >> $JOBFILE
    echo '#SBATCH --mail-type=END'                                                  >> $JOBFILE
    echo "#SBATCH --mail-user=$MAIL"                                                >> $JOBFILE
    echo '# Wall clock limit:'                                                      >> $JOBFILE
    echo "#SBATCH --time=${jobtime}"                                                >> $JOBFILE
    echo '#SBATCH --no-requeue'                                                     >> $JOBFILE
    echo '# Setup of execution environment'                                         >> $JOBFILE
    echo '#SBATCH --export=NONE'                                                    >> $JOBFILE
    echo '#SBATCH --get-user-env'                                                   >> $JOBFILE
    echo "#SBATCH --account=$projectID"                                             >> $JOBFILE
    echo "#SBATCH --partition=$class"                                               >> $JOBFILE
    echo '# Number of nodes and MPI tasks per node:'                                >> $JOBFILE
    echo "#SBATCH --nodes=$num_nodes"                                               >> $JOBFILE
    echo "#SBATCH --ntasks=$nproc"                                                  >> $JOBFILE
    echo "#SBATCH --ear=off"               	                                    >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo '#constraints are optional'                                                >> $JOBFILE
    echo '#--constraint="scratch&work"'                                             >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo '#Important'                                                               >> $JOBFILE
    echo 'module load slurm_setup'                                                  >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo '. /etc/profile '                                                          >> $JOBFILE 
    echo '. /etc/profile.d/modules.sh'                                              >> $JOBFILE
    echo 'source ~/.bashrc'                                                         >> $JOBFILE
    echo ''                                                                         >> $JOBFILE     
    echo "export SEM_TASK=$job"                                                     >> $JOBFILE
    echo "export DO_ACTA=$do_ACTA"                                                  >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo "export CATALOG=${CATALOG}"                                                >> $JOBFILE
    echo "export SUB_RUN=${SUB_RUN}"                                                >> $JOBFILE
    echo "export RUN_TYPE=${RUN_TYPE}"                                              >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    #echo 'export jobtype=`grep -m 1 job_type $0 | awk '"'{print \$3}'"'`'           >> $JOBFILE
    echo 'export jobname=`grep -m 1 '"'SBATCH --job-name'"' $0 | sed -s s/.*=// `'  >> $JOBFILE
    echo 'export NPROC=`grep -m 1 '"'SBATCH --ntasks'"' $0 | sed -s s/.*=// `'      >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    
#    # Debugging
#    echo ''                                                                         >> $JOBFILE
#    echo ' echo $jobname $NPROC'                                                    >> $JOBFILE
#    echo ''                                                                         >> $JOBFILE

# TETHYS-2G
elif [ x$MACHINE == x$MACHINE_TETHYS_2G ]
then	  
 
    mod=`awk 'BEGIN {print '$nproc'%'$CORES_PER_NODE'}'`
    if [ $mod -eq 0 ]
    then
        num_nodes=`awk 'BEGIN {print int('$nproc'/'$CORES_PER_NODE')}'`
    else
        num_nodes=`awk 'BEGIN {print int('$nproc'/'$CORES_PER_NODE')+1}'`
    fi

    # SuperMUC-NG
    if [ $num_nodes -le 22 ]
    then
        if [ $num_nodes -le 2 ]
        then
            class='TEST'
        else
            class='MID'
        fi
    elif [ $num_nodes -le 52 ]
    then
        class='BIG'
    fi

    echo "#!/bin/bash"                                                               > $JOBFILE
    
    echo '# Job Name and Files (also -J|--job-name)'                                >> $JOBFILE
    echo "#SBATCH --job-name=$jobname"                                              >> $JOBFILE
    echo '# Output and error (also --output, --error):'                             >> $JOBFILE
    echo "#SBATCH -o $STD_LOGDIR/%x.%j.out"                                         >> $JOBFILE
    echo "#SBATCH -e $STD_LOGDIR/%x.%j.err"                                         >> $JOBFILE
    echo '# Initial working directory (also --chdir):'                              >> $JOBFILE
    echo '#SBATCH -D ./'                                                            >> $JOBFILE
    echo '# Notification and type'                                                  >> $JOBFILE
    echo '#SBATCH --mail-type=END'                                                  >> $JOBFILE
    echo "#SBATCH --mail-user=$MAIL"                                                >> $JOBFILE
    echo '# Wall clock limit:'                                                      >> $JOBFILE
    echo "#SBATCH --time=${jobtime}"                                                >> $JOBFILE
    echo '#SBATCH --no-requeue'                                                     >> $JOBFILE
    echo '# Setup of execution environment'                                         >> $JOBFILE
    echo '#SBATCH --export=ALL'                                                     >> $JOBFILE
    echo '#SBATCH --get-user-env'                                                   >> $JOBFILE
    echo "#SBATCH --partition=$class"                                               >> $JOBFILE
    echo '# Number of nodes and MPI tasks per node:'                                >> $JOBFILE
    echo "#SBATCH --nodes=$num_nodes"                                               >> $JOBFILE
    echo "#SBATCH --ntasks=$nproc"                                                  >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo '#constraints are optional'                                                >> $JOBFILE
    echo '#--constraint="scratch&work"'                                             >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo '. /etc/profile '                                                          >> $JOBFILE 
    echo '. /etc/profile.d/modules.sh'                                              >> $JOBFILE
    echo '. ${CONDA_PREFIX_1}/etc/profile.d/conda.sh || . ${CONDA_PREFIX}/etc/profile.d/conda.sh' >> $JOBFILE
    echo 'source ~/.bashrc'                                                         >> $JOBFILE
    echo ''                                                                         >> $JOBFILE     
    echo ''                                                                         >> $JOBFILE
    echo "export SEM_TASK=$job"                                                     >> $JOBFILE
    echo "export DO_ACTA=$do_ACTA"                                                  >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    echo "# DO NOT CHANGE THE FOLLOWING 3                                   "       >> $JOBFILE
    echo "export CATALOG=${CATALOG}"                                                >> $JOBFILE
    echo "export SUB_RUN=${SUB_RUN}"                                                >> $JOBFILE
    echo "export RUN_TYPE=${RUN_TYPE}"                                              >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    #echo 'export jobtype=`grep -m 1 job_type $0 | awk '"'{print \$3}'"'`'           >> $JOBFILE
    echo 'export jobname=`grep -m 1 '"'SBATCH --job-name'"' $0 | sed -s s/.*=// `'  >> $JOBFILE
    echo 'export NPROC=`grep -m 1 '"'SBATCH --ntasks'"' $0 | sed -s s/.*=// `'      >> $JOBFILE
    echo ''                                                                         >> $JOBFILE
    
    # Debugging
    echo ''                                                                         >> $JOBFILE
    echo ' echo $jobname $NPROC'                                                    >> $JOBFILE
    echo ' sed -i"_tmp" "s/^LOCAL_PATH.*$/&_${SLURM_JOB_ID}/g" DATA/Par_file'       >> $JOBFILE
    echo ' export LOCAL_PATH=$( grep "LOCAL_PATH" "DATA/Par_file" | sed "s/.*= //" ) ' >> $JOBFILE
    echo ' echo "LOCAL_PATH = ${LOCAL_PATH}" '                                      >> $JOBFILE
    echo " PATH=${SYMLAB_BINDIR}:\${PATH} "                                          >> $JOBFILE
    echo ''    



    echo ''                                                                         >> $JOBFILE
    #echo 'mkdir -p "${SEM_RUNS}/${jobname}"'                                        >> $JOBFILE
    echo 'pdsh -R ssh -f ${SLURM_JOB_NUM_NODES} -w ${SLURM_JOB_NODELIST} \'         >> $JOBFILE
    echo '"mkdir -p ${LOCAL_PATH} && \'                                             >> $JOBFILE
    echo 'mkdir -p ${LOCAL_PATH}/OUTPUT "'                                          >> $JOBFILE

    echo "    source "${SYMLAB_SU_SCRIPTS}/py37.sh impi""                           >> $JOBFILE
fi

echo ''                                                                             >> $JOBFILE     
if [ "$NUMBER_SIM_RUNS" = 1 ]
then 
    echo 'source $SEM3D_HOME/utils/SYMLab/job_run_SEM3D.main'                          >> $JOBFILE
elif [ "$NUMBER_SIM_RUNS" -gt 1 ] && [ ! "$RUN_TYPE" = "3D1D" ]
then
    echo 'source $SEM3D_HOME/utils/SYMLab/job_run_SEM3D_simultaneous.main'             >> $JOBFILE	
elif [ "$NUMBER_SIM_RUNS" -gt 1 ] && [ "$RUN_TYPE" = "3D1D" ]
then
    echo 'source $SEM3D_HOME/utils/SYMLab/job_run_SEM3D_3D1D_simultaneous.main'        >> $JOBFILE	
else
    echo "NUMBER_OF_SIMULTANEOUS_RUNS not recognized"                              
    exit 12 
fi
echo ''                                                                             >> $JOBFILE     

echo 'if [ x$DO_ACTA == xy ] '                                                      >> $JOBFILE
echo 'then'                                                                         >> $JOBFILE
echo "    source "${SYMLAB_SU_SCRIPTS}/py37.sh impi""                               >> $JOBFILE
echo "    PYTHONPATH="${ACTA_HOME}:${PYTHONPATH}""                                  >> $JOBFILE
echo "    source "${ACTA_JF_LOCAL}" \$NPROC \"\" \"${JOBFILE}\""                    >> $JOBFILE
echo "    source "${SYMLAB_SU_SCRIPTS}/py37_quit.sh""                               >> $JOBFILE
echo 'fi'                                                                           >> $JOBFILE


if [ x$MACHINE == x$MACHINE_TETHYS_2G ]
then
   echo ''                                                                          >> $JOBFILE 
echo "    source "${SYMLAB_SU_SCRIPTS}/py37_quit.sh""                               >> $JOBFILE
   echo ''                                                                          >> $JOBFILE
   echo 'pdsh -R ssh -f ${SLURM_JOB_NUM_NODES} -w ${SLURM_JOB_NODELIST} "\'         >> $JOBFILE
   echo 'rm -rf ${LOCAL_PATH} "'                                                    >> $JOBFILE
   echo 'mv DATA/Par_file_tmp DATA/Par_file'                                        >> $JOBFILE
fi


echo ''
echo " *** Finished creating $JOBFILE! *** "
echo ''

