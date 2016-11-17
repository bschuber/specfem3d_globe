#!/bin/bash

source ~/.bashrc

job=$1
job_type=$2
tmp=$3
tmp2=$4
tmp3=$5
#src_version=$3

do_config=${tmp:='y'}
do_compile=${tmp2:='y'}

jobfile=${tmp3:='job_run_SEM3D'}

do_ACTA=`grep 'export DO_ACTA' $jobfile | sed -s 's/.*=//'`
ACTA_INPUT_EX=$ACTA_HOME/utils/run_ACTA-Py.in.example
ACTA_INPUT=run_ACTA-Py.in

BINDIR=./bin

NPROC=`$SEM_HOME/shell_scripts/get_SEM_nproc.sh`

export jobtype=`grep -m 1 job_type $jobfile | awk '{print $4}'`
export jobname=`grep -m 1 job_name $jobfile | awk '{print $4}'`

if [ $jobtype == MPICH ]
then
	export MPI_VERSION=INTEL
else
	export MPI_VERSION=IBM
fi

MACHINE_FILE=
if [ $MACHINE == $MACHINE_SUPERMUC ]
then
    read -p " Please give the machine-file specifying the hosts to be used for the run [] " MACHINE_FILE
fi

source $SEMCM_SETUP/set_MPIRUN_NPROC.sh $NPROC $MACHINE_FILE
source $SEMCM_SETUP/setup_ASDF.sh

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

stat=0

#LP=(`grep LOCAL_PATH $I_DIR/Par_file`)
#
##if ! test -d ${LP[2]}
##then
##echo ' Directory "'${LP[2]}'" does not exist! '
##  read -p ' Do you want to create it?                          [y] ' flag
##        case $flag in '') flag=y; esac
##
##  if [ $flag != y ]; then stat=1; 
##  else 
#  mkdir -p ${LP[2]}
##  fi
##fi

LOCAL_PATH=`grep LOCAL_PATH DATA/Par_file | sed 's/.*= //'`
LOCAL_PATH_LINK=$SEM_LOCAL_PATH/$jobname

#test -d $LOCAL_PATH_LINK
#if [ $? != 0 ]; then mkdir $LOCAL_PATH_LINK; fi
mkdir -p $LOCAL_PATH_LINK
rm -f $LOCAL_PATH
ln -s $LOCAL_PATH_LINK $LOCAL_PATH

#if ! test -d OUTPUT_FILES
#then
#echo ' Directory "OUTPUT_FILES" does not exist! '
#  read -p ' Do you want to create it?                          [y] ' flag
#        case $flag in '') flag=y; esac
#
#  if [ $flag != y ]; then stat=1; 
#  else
  mkdir -p OUTPUT_FILES
#  fi
#fi

mkdir -p log-files

#if [ $ARCH == 'THERA' ]
#then
#	if ! test -d OUTPUT_FILES/seismograms
#	then
#	echo ' Directory "OUTPUT_FILES/seismograms" does not exist! '
#	  read -p ' Do you want to create it?                          [y] ' flag
#	        case $flag in '') flag=y; esac
#	
#	  if [ $flag != y ]; then stat=1; 
#	  else 
#	  mkdir OUTPUT_FILES/seismograms
#	  fi
#	fi
#
#else

	NCMT=0
	for CMTs in DATA/CMTSOLUTION_*
	do
		NCMT=$(($NCMT+1))
		CMTSOLUTION=`basename $CMTs`

		hdur=`sed -n 4p DATA/$CMTSOLUTION | awk '{print $3}'`

		t=(`echo "$hdur == 0.0" | bc -l`)

		if [ $t -ne 1 ]
		then

			flag_check=
        		read -p "Is the value of hdur=$hdur in DATA/CMTSOLUTION ok? [y] " flag_check
    			flag=$flag_check
    			case $flag_check in '') flag=y; ;; esac

  			if [ $flag != y ]
	  		then 
        			read -p " Please give new value for hdur! [0.0000] " hdur_new
    				case $hdur_new in '') hdur_new='0.0000'; ;; esac
				vi -e -s -c "4s/:.*/:   $hdur_new/" -c 'x' DATA/$CMTSOLUTION
			fi
		fi

		#if ! test -d OUTPUT_FILES/seismograms_$CMTSOLUTION
		#then
		#	echo ' Directory "OUTPUT_FILES/seismograms_'$CMTSOLUTION'" does not exist! '
	  #		read -p ' Do you want to create it?                          [y] ' flag
	  #      	case $flag in '') flag=y; esac
	
	  #		if [ $flag != y ]
		#       	then 
		#		stat=1; 
	  #		else 
        if [ `$SEM_HOME/shell_scripts/check_SEM_generate_seismo_subdir.sh` == .true. ]
        then
	        mkdir -p OUTPUT_FILES/seismograms_$CMTSOLUTION
		    for ((j=0;j<$NPROC;j++))
		    do
                mkdir -p OUTPUT_FILES/seismograms_$CMTSOLUTION/proc_`printf %06i $j`
		    done
        fi

	  #		fi
		#fi
	
	# 15.04.2010: Now we enforce a new link all the time as it is possible to use
	# different CMTSOLUTION files for the same model and mesh
	#if ! test -h OUTPUT_FILES/seismograms
	#then
		if [ $NCMT -eq 1 ]
		then
            cd DATA
            rm -f CMTSOLUTION
			ln -s $CMTSOLUTION CMTSOLUTION 
            cd -

            if [ `$SEM_HOME/shell_scripts/check_SEM_generate_seismo_subdir.sh` == .true. ]
            then
			    rm -f OUTPUT_FILES/seismograms
			    ln -sv seismograms_$CMTSOLUTION OUTPUT_FILES/seismograms
            fi
		fi
	#fi
	done

#fi

if ! test -d Visualization
then
echo ' Directory "Visualization" does not exist! '
  read -p ' Do you want to create it?                          [y] ' flag
        case $flag in '') flag=y; esac

  if [ $flag != y ]; then stat=1; 
  else
  mkdir Visualization
  fi
fi


if [ $do_ACTA == y ]
then
  if ! test -s $ACTA_INPUT
  then
    cp $ACTA_INPUT_EX $ACTA_INPUT
  fi


  echo "*** Please edit the file $ACTA_INPUT!     ***"
  read -p "*** Please enter the editor command to use! " edit_cmd
  echo ""
  $edit_cmd $ACTA_INPUT
  if [ $? -ne 0 ]
  then
    stat=1
  fi
  echo ""
  echo "*** New ACTA input file $ACTA_INPUT created! ***"
  echo ""

fi

if [ $stat -eq 1 ]
then
echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
exit
fi

case $job_type in --inter-active) job_type=-i;esac
case $job_type in --batch-job) job_type=-b;esac


if [ $do_config == 'y' ]
then
    if test `awk '/OUTPUT_SEISMOS_ASDF/ {if ($3==".true.") print "ASDF"}' DATA/Par_file`
    then
	    ./configure FC=$SEM_FC CC=$SEM_CC MPIFC=$SEM_MPIFC --with-asdf ASDF_LIBS="$ASDF_LIBS $HDF5_LDFLAGS" FCFLAGS=$HDF5_FCFLAGS
    else
	    ./configure FC=$SEM_FC CC=$SEM_CC MPIFC=$SEM_MPIFC ASDF_LIBS=''
    fi

	#./my_configure $SEM_FC $SEM_CC $SEM_MPIFC
fi

if [ $MACHINE == $MACHINE_SUPERMUC ]
then
    if [ $MPI_VERSION == IBM ]
    then
        ersetzt_in setup/constants.h 'NREC_SUBSET_MAX = .*' 'NREC_SUBSET_MAX = 200'
    elif [ $MPI_VERSION == INTEL ]
    then
        ersetzt_in setup/constants.h 'NREC_SUBSET_MAX = .*' 'NREC_SUBSET_MAX = 1000'
    fi
fi


if [ $do_compile == 'y' ]
then
  make clean
	make $executable
	if [ $? -ne 0 ]
	then
		echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
		echo " *** Unable to compile $executable *** " 
		exit
	fi

   make xcheck_input
  if [ $? -ne 0 ]
  then
	  echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
	  echo " *** Unable to compile xcheck_input *** " 
	  exit
  fi

else # do_compile == 'n'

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

#echo $job > in.txt
##echo $src_version >> in.txt
#echo $job_type >> in.txt
#echo $SEM_MACHINE >> in.txt
#echo $NCMT	  >> in.txt
#if [ $SEM_MACHINE = SUPERMUC ]
#then
#	echo $CORES_PER_NODE >> in.txt
#else
#	echo 0               >> in.txt
#fi

if [ $SEM_MACHINE == 'SUPERMUC' ]
then
  poe $BINDIR/xcheck_input  > check_input.log 2> /dev/null
  rm -Rf fort.42
else
  #$BINDIR/xcheck_input < in.txt > check_input.log #2> /dev/null
  $BINDIR/xcheck_input  > check_input.log 2> /dev/null
fi

nproc_check_input=`grep 'MPI processes' check_input.log | awk '{print $3}'`

success=(`grep -o SUCCESFUL check_input.log`)

        if [ $? != 0 ]
        then
        echo ' '
        echo '             *** CHECK_RUN was not succesful !!! ***              '
        echo ' '
        echo '             *** Job has not been submitted  !!! ***              '
        echo ' '
        exit
        fi

#rm in.txt


## BS BS 13.06.2016: We do not check DATA/CMTSOLUTION in check_input.f90 any more
## If these tests are necessary, they can be done from within this script
NLINES_PER_CMTSOLUTION=`grep NLINES_PER_CMTSOLUTION_SOURCE setup/constants.h | sed 's/.* = //'`
NLINES_CMTSOLUTION=`wc -l DATA/CMTSOLUTION | awk '{print $1}'`
hdur=`grep 'half duration:' DATA/CMTSOLUTION | awk '{print $3}' | sort -n | head -1`

if [ $NLINES_PER_CMTSOLUTION != $NLINES_CMTSOLUTION ]
then
  if [ `isequal $hdur 0.0` != 0 ]
  then
		echo ""
		echo "*** One t_cmt must be zero, others positive!      ***"
		echo "*** Please edit and correct DATA/CMTSOLUTION!     ***"
		read -p "*** Please enter the editor command to use! " edit_cmd
		echo ""
		$edit_cmd DATA/CMTSOLUTION
  fi
else
  if [ `isequal $hdur 0.0` != 0 ]
  then
    MOVIE_S=`grep MOVIE_SURFACE DATA/Par_file | awk '{print $3}'`
    MOVIE_V=`grep MOVIE_VOLUME DATA/Par_file | awk '{print $3}'`

    if [ $MOVIE_S == '.false.' && $MOVIE_V == '.false.' ]
    then

		  echo ""
	    echo "*** Half duration is not 0.0, but MOVIE_* = .false."
	    echo "*** Maybe better change half duration to 0.0    ***"
    	flag_check=
            read -p "Is the value of hdur in DATA/CMTSOLUTION ok? [y] " flag_check
        	flag=$flag_check
        	case $flag_check in '') flag=y; ;; esac
    
    	if [ $flag == y ]
    	then
    		echo ""
    		echo "*** Leaving hdur as is in DATA/CMTSOLUTION! ***"
    		echo ""
    	else
    		echo ""
    		echo "*** Please edit and correct DATA/CMTSOLUTION!     ***"
    		read -p "*** Please enter the editor command to use! " edit_cmd
    		echo ""
    		$edit_cmd DATA/CMTSOLUTION
    		echo ""
    		hdur=`grep 'half duration:' DATA/CMTSOLUTION`
    		echo "*** New value of $hdur! ***"
    		echo ""
    	fi

    fi
  fi
fi


#hdur_test=`grep 'Maybe better change half duration to 0.0' check_input.log`
#if [ ! -z "$hdur_test" ]
#then
#	grep -A 3 -B 3  'Maybe better change half duration to 0.0' check_input.log
#fi


  #NCHUNKS=(`grep NCHUNKS $I_DIR/Par_file`)
  #np=(`grep NPROC_XI $I_DIR/Par_file`)
  #nproc=$[${np[2]}*${np[2]}*${NCHUNKS[2]}]
  nproc=`$SEM_HOME/shell_scripts/get_SEM_nproc.sh`

  if [ $nproc_check_input -ne $nproc ]
  then
        echo ''
        echo ' NPROC in Par_file and check_input.log are not the same '
        echo ''
        echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
        echo ''
        exit
  fi

  case $job_type in
        -i|--inter-active)

  echo ' '
  echo '             *** JOB '$dir ' ' $job ' started   ***           ' 
  echo ' '
  	if [ $SEM_MACHINE = 'TETHYS' ]
	then
        	#mpirun.mpich-intel -np $nproc ./$executable

  		read -p ' Please give a machinefile for TETHYS [ /DATA/TETHYS.machines.128 ] ' machine_file
        	case $machine_file in '') machine_file=/DATA/TETHYS.machines.128 ; esac
		echo Calling: $MPIRUN_NPROC -machinefile $machine_file -nolocal $BINDIR/$executable
		$MPIRUN_NPROC -machinefile $machine_file -nolocal $BINDIR/$executable
	else
        	#mpiexec -n $nproc ./$executable
		echo Calling: $MPIRUN_NPROC $BINDIR/$executable
		$MPIRUN_NPROC $BINDIR/$executable
	fi

                ;;

        -b|--batch-job)

        # check_batch_script

	#echo Here 1

	if [ $SEM_MACHINE = SUPERMUC ]
	then
        	nproc_batch=(`grep -m 1 total_tasks $jobfile | awk '{print $4}'`)
        	num_nodes=(`grep -m 1 'node =' $jobfile | awk '{print $4}'`)
	else
		nproc_batch=(`grep $MPIRUN_NPROC $jobfile`)
	fi

  if [ $nproc_batch -ne $nproc ]
  then
    echo ''
    echo ' NPROC in Par_file and job_SEM_'$job' are not the same '
    echo ''
    echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
    echo ''
    exit
  fi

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

	if [ $job == both ]
	then
		this_path=(`pwd`)
		#cd $SEM_HOME
		if [ $do_compile == 'y' ]
		then
      make clean
      make xmeshfem3D
			#make xcreate_header_file
			#./xcreate_header_file
			make xspecfem3D
			if [ $? != 0 ]
			then
				echo ''
				echo ' *** Compilation of specfem3D for job both was not successful! *** '
				echo ''
				echo ' *** Please check source and try to recompile! ***'
				exit
			else
				cd $this_path
				#rm xspecfem3D
			fi

    else # do_compile == 'n'

      if ! test -x $BINDIR/xspecfem3D
      then
        make xspecfem3D
 	      if [ $? -ne 0 ]
	      then
		      echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
		      echo " *** Unable to compile xspecfem3D *** " 
		      exit
	      fi
      fi

    fi # do_compile
	
#		if ! [ $SEM_MACHINE = SUPERMUC ]
#		then
#	
#	  	if [ ${nproc_batch[2]} -ne ${nproc_batch[8]} ]
#	        then
#	          echo ''
#	          echo ' NPROC in job_SEM_'$job' is not the same for mesher and solver'
#	          echo ''
#	          echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
#	          echo ''
#	          exit
#	        fi
#		fi
	fi
	
	if [ $SEM_MACHINE = SUPERMUC ]
	then
		submit_cmd=llsubmit
	else
		submit_cmd=qsub
	fi
	
	#echo Here 
	$submit_cmd $jobfile
	
	if [ $? -eq 0 ]
	then
		echo ' '
	  	echo '             *** JOB '$dir ' ' $job ' submitted ***           ' 
	  	echo ' '
	else
	  	echo ' '
	        echo '             *** JOB HAS NOT BEEN SUBMITTED! *** ' 
	  	echo ' '
	fi
		;;
 	esac


#else
#
#          echo ''
#          echo ' *** JOB HAS NOT BEEN SUBMITTED! *** ' 
#          echo ''
#fi
