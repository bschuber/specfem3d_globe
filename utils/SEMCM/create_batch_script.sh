#!/bin/bash

JOBFILE=$1

name=$2

nproc=$3

job=$4

#NCMT=$5

#do_ACTA=$5

do_ACTA_default=n

duration_default=48 # default

BINDIR=./bin

MAIL=$SEM_MAIL #bernhard.schuberth@geophysik.uni-muenchen.de

if ! test -n $MAIL
then
echo ''
  #read -p " Give e-mail address for job notification " MAIL
  MAIL=`ask_user_NUM-CHAR " Give e-mail address for job notification " `
fi

echo ''
  #read -p " Give approximated duration of batch job (hours)   [$duration_default] " duration
  #      case $duration in '') duration=$duration_default; esac
  duration=`ask_user_NUM-CHAR " Give approximated duration of batch job (hours) " $duration_default`

  if [ $duration -gt 48 ]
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

# Check if we need to run ACTA-Py at the end of the job
ACTA_JOBFILE=$ACTA_HOME/utils/run_ACTA-Py.sh

echo ''
#read -p " Do you wish to run ACTA-Py at the end of the simulation [$do_ACTA_default] " do_ACTA
#        case $do_ACTA in '') do_ACTA=$do_ACTA_default; esac
do_ACTA=`ask_user_NUM-CHAR " Do you wish to run ACTA-Py at the end of the simulation " $do_ACTA_default`

#if [ $do_ACTA == y ]
#then
# ln -sf $ACTA_JOBFILE .
# ACTA_JF_LOCAL=`basename $ACTA_JOBFILE`
#else
#  do_ACTA='n'
#fi
ACTA_JF_LOCAL=$ACTA_JOBFILE


  if [ $ARCH == 'THERA' ]
  then
  #read -p ' USING "'$FC'" as Fortran compiler. OK? [y]/n ' ans
  ans=`ask_user_LOGICAL " USING $FC as Fortran compiler. OK? y/n " true `
        if ! $ans
        then
            #read -p ' Pleae give compiler to use: ' FC
            FC=`ask_user_NUM-CHAR " Pleae give compiler to use " ` 
            export FC
        fi
  fi

nproc2=$nproc

#if [ $nproc -gt 120 ]
#then
# if [ $nproc -lt 240 ]
# then
# nproc2=$[ $nproc/2 ]
# elif [ $nproc -ge 240 ]
# then
# nproc2=$[ $nproc/3 ]
# fi
#fi

if [ $SEM_MACHINE == 'ALTIX' ]
then

if [ $nproc -gt 120 ]
then
 if [ $nproc -lt 240 ]
 then
 nproc2=$[ $nproc/2 ]
 elif [ $nproc -ge 240 ]
 then
 nproc2=$[ $nproc/3 ]
 fi
fi

echo '#!/bin/bash' > $JOBFILE 
echo '#$-o '$SEM_HOME'/RUNS/'$name'/SEM_'$job'_'$name'.out -j y' >> $JOBFILE 
echo '#$-N '$name >> $JOBFILE 
echo '#$-l h_rt='$duration':00:00' >> $JOBFILE 
echo '#$-S /bin/bash' >> $JOBFILE 
echo '#$-pe numa '$nproc2 >> $JOBFILE 
echo '#$-M '$MAIL >> $JOBFILE 
echo '#$-m abe' >> $JOBFILE 
echo '#$-cwd' >> $JOBFILE 
echo '. /etc/profile ' >> $JOBFILE 
echo 'source ~/.bashrc' >> $JOBFILE 

elif [ $SEM_MACHINE == 'THERA' ]
then

if [ $nproc -gt 160 ]
then
    echo 'NPROC greather than 160! PLEASE use different configuration on THERA!'
    echo ''
    echo '          !!!!!!!!NO BATCH SCRIPT WILL BE CREATED!!!!!!!!'
else
    nproc2=$nproc

    echo '#!/bin/bash' > $JOBFILE 
    echo '#$-o '$SEM_HOME'/RUNS/'$name'/SEM_'$job'_'$name'.out -j y' >> $JOBFILE 
    echo '#$-N '$name >> $JOBFILE 
    echo '#$-S /bin/bash' >> $JOBFILE 
    echo '#$-pe ompi '$nproc2 >> $JOBFILE 
    echo '#$-q ib.q' >> $JOBFILE 
    echo '#$-M  '$MAIL >> $JOBFILE 
    echo '#$-m abe' >> $JOBFILE 
    echo '#$-cwd' >> $JOBFILE 
    echo '. /etc/profile ' >> $JOBFILE 
    echo 'export FC='$FC >> $JOBFILE
    echo 'source ~/.bash_profile' >> $JOBFILE 
    
fi

elif [ $SEM_MACHINE == 'HLRB2' ]
then

#if [ $nproc -gt 512 ]
#then
## if [ $nproc -lt 248 ]
## then
# nproc2=$[ $nproc/2 ]
## elif [ $nproc -ge 248 ]
## then
## nproc2=$[ $nproc/3 ]
## fi
#fi

  pack=n

  #read -p ' Do You want to put the job on one partition (place=pack)? [n]/y ' ans
  ans=`ask_user_LOGICAL " Do You want to put the job on one partition (place=pack)? " false `
        if $ans
        then
            pack=y
        fi

nproc2=$nproc

## BS BS 04.04.2011
## It seems that on HLRB2, the requirement for int*4 procs is not existing anymore.
## Therefore, we skip the following calculation from now on.
#int=(`echo "$nproc2/4" | bc `)
#float=(`echo "$nproc2/4" | bc -l`)
#
#t=(`echo "$int == $float" | bc -l`)
#
#if [ $t -ne 1 ] 
#then
#
#nproc2=$[ ($int + 1)*4 ]
#
#fi

name2=$name

name_len=(`echo $name2 | wc | awk '{print $3}'`)

if [ $name_len -gt 16 ]
then
  #read -p ' Please give a job name with less than 16 characters ' name2
  name2=`ask_user_NUM-CHAR " Please give a job name with less than 16 characters " `
fi

echo '#!/bin/bash' > $JOBFILE 
echo '#PBS -o '$SEM_HOME'/RUNS/'$name'/SEM_'$job'_'$name'.out ' >> $JOBFILE 
echo '#PBS -j oe' >> $JOBFILE 
echo '#PBS -N '$name2 >> $JOBFILE 
echo '#PBS -l select='$nproc2':ncpus=1' >> $JOBFILE 
echo '#PBS -l walltime='$duration':00:00' >> $JOBFILE 
echo '#PBS -S /bin/bash' >> $JOBFILE 
echo "#PBS -M $MAIL" >> $JOBFILE 
echo '#PBS -m abe' >> $JOBFILE 
if [ pack == 'y' ]
then
    echo '#PBS -l place=pack' >> $JOBFILE 
else
    echo '#' >> $JOBFILE 
fi
echo 'cd '$SEM_HOME'/RUNS/'$name >> $JOBFILE 
echo '. /etc/profile ' >> $JOBFILE 
echo 'source ~/.bashrc' >> $JOBFILE 



elif [ $SEM_MACHINE == 'SUPERMUC' ]
then

    mod=`awk 'BEGIN {print '$nproc'%'$CORES_PER_NODE'}'`
    if [ $mod -eq 0 ]
    then
        num_nodes=`awk 'BEGIN {print int('$nproc'/'$CORES_PER_NODE')}'`
    else
        num_nodes=`awk 'BEGIN {print int('$nproc'/'$CORES_PER_NODE')+1}'`
    fi

    # Phase 2
    if [ $LRZ_SUB_ARCH == Haswell_EP ]
    then
        if [ $num_nodes -le 20 ]
        then
            class='micro'
        elif [ $num_nodes -le 512 ]
        then
            class='general'
        else
            class='large'
        fi
    # Phase 1, Thin Nodes
    elif [ $LRZ_SUB_ARCH == SandyBridge_EP ]
    then
        if [ $num_nodes -le 32 ]
        then
            class='test'
        elif [ $num_nodes -le 512 ]
        then
            class='general'
        else
            class='large'
        fi
    fi

echo "#!/bin/bash"                                                       > $JOBFILE
echo "#@ job_name = $name"                                              >> $JOBFILE
echo "#@ job_type = $LL_JOB_TYPE"                                       >> $JOBFILE
echo "#@ class = $class"                                                >> $JOBFILE
echo '#@ error = log-files/$(job_name).log '                            >> $JOBFILE
echo '#@ output = log-files/$(job_name).out '                           >> $JOBFILE
echo "#@ initialdir = ."                                                >> $JOBFILE
echo "#@ wall_clock_limit = `printf %02i $duration`:00:00 "             >> $JOBFILE
echo "#@ total_tasks = $nproc"                                          >> $JOBFILE
echo "#@ node = $num_nodes"                                             >> $JOBFILE
echo "#@ network.MPI = sn_all,not_shared,us"                            >> $JOBFILE
echo "#@ notify_user = $MAIL"                                           >> $JOBFILE
echo "#@ notification = always"                                         >> $JOBFILE
echo "#@ energy_policy_tag = SEM3D_np$nproc"                            >> $JOBFILE
echo "#@ minimize_time_to_solution = yes"                               >> $JOBFILE
echo "#@ queue"                                                         >> $JOBFILE
echo ''                                                                 >> $JOBFILE
echo '. /etc/profile '                                                  >> $JOBFILE 
echo '. /etc/profile.d/modules.sh'                                      >> $JOBFILE
echo 'source ~/.bashrc'                                                 >> $JOBFILE
echo ''                                                                 >> $JOBFILE     
echo "export SEM_TASK=$job"                                             >> $JOBFILE
echo "export DO_ACTA=$do_ACTA"                                          >> $JOBFILE
echo ''                                                                 >> $JOBFILE
echo 'export jobtype=`grep -m 1 job_type $0 | awk '"'{print \$4}'"'`'   >> $JOBFILE
echo 'export jobname=`grep -m 1 job_name $0 | awk '"'{print \$4}'"'`'   >> $JOBFILE
echo 'export NPROC=`grep -m 1 total_tasks $0 | awk '"'{print \$4}'"'`'  >> $JOBFILE
echo ''                                                                 >> $JOBFILE
echo 'if [ $jobtype == MPICH ]'                                         >> $JOBFILE
echo 'then'                                                             >> $JOBFILE
echo '    export MPI_VERSION=INTEL'                                     >> $JOBFILE
echo 'else'                                                             >> $JOBFILE
echo '    export MPI_VERSION=IBM'                                       >> $JOBFILE
echo 'fi'                                                               >> $JOBFILE


fi



#echo ''                                                                 >> $JOBFILE     
#echo 'source $SEMCM_SETUP/setup_MPI.sh $MPI_VERSION'                    >> $JOBFILE

#echo ''                                                                 >> $JOBFILE     
#echo 'source $SEMCM_SETUP/setup_ASDF.sh'                                >> $JOBFILE

#echo ''                                                                 >> $JOBFILE     
#echo 'NPROC=`$SEM_HOME/utils/SEMCM/get_SEM_nproc.sh`'                 >> $JOBFILE

echo ''                                                                 >> $JOBFILE     
echo 'source $SEM_HOME/utils/SEMCM/job_run_SEM3D.main'                  >> $JOBFILE
echo ''                                                                 >> $JOBFILE     
echo 'if [ $DO_ACTA == y ] '                                            >> $JOBFILE
echo 'then'                                                             >> $JOBFILE
echo "    source $ACTA_JF_LOCAL \$NPROC"                                >> $JOBFILE
echo 'fi'                                                               >> $JOBFILE


echo ''
echo " *** Finished creating $JOBFILE! *** "
echo ''

