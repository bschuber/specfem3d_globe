#!/bin/bash

cur_dir=(`pwd`)

echo ''
echo '*********************************************************************************'
echo '    setup_SEM_job: preconfiguration '
echo '*********************************************************************************'
echo ''

case $1 in 
       ''|-h|--help)
       echo " Usage: $0 <Simulation_directory_name> "
       exit
       ;;

       -d|--dryrun)
       echo " DRY RUN, only create SEM3D directory; final job will not be submitted "
       CHECK_AND_SUBMIT="false"
       shift
       ;;
esac

dir="$1"

#############################################################################
# Defaults

update_src=false
USE_unclean_git=false

USE_MCM=true

jobfile='job_run_SEM3D'
job='both'
job_type='-b'
create_Par_file_type='s'

set_hdur=true

do_configure_SEM3D=true
do_make_SEM3D=true

# End of defaults
#############################################################################


#############################################################################
# Setup the local directory containing the current run

# first check if there exists a root directory that is also a SEM_RUN directory
if [ -f "${cur_dir}/${STD_IDIR}/${STD_IFILE}" ] && [ -f "${cur_dir}/${STD_DDIR}/Par_file" ]
then
    echo ''
    echo " Current directory is already a SEM_RUN directory: "
    SUB_RUN=`ask_user_LOGICAL " Inherit directory basename, \"${STD_IDIR}\" and \"${STD_DDIR}/Par_file\" from current directory?" true`
else 
    SUB_RUN=false
fi


# for computing large catalogs we can create new sub-directories 
# atm limited to 200 jobs
if [ "$SUB_RUN" = "true" ]
then 
    var_id=( $( seq 1 1 200 ) )  # atm create a maximum of 200 jobs
    tmp_job=$( basename "${cur_dir}" ) 
for id in ${var_id[@]}
do 
    if ( ! test -d "${tmp_job}_tmp_job_${id}" )
    then
        #mkdir -p "${tmp_job}_tmp_job_${id}"
        dir="${tmp_job}_tmp_job_${id}"
        break
    fi
done
fi


SETUP_DIR="$cur_dir" 

commit_ID_file=$dir/$STD_LOGDIR/commit_IDs.txt
if ( ! test -d "${SETUP_DIR}/${dir}" )
then
  mkdir -p "${SETUP_DIR}/${dir}"
  cp -RL ${SEM3D_HOME}/RUNS/RUN_TEMPLATE/* "${SETUP_DIR}/${dir}/"
  mkdir -p ${SETUP_DIR}/${dir}/$STD_LOGDIR
  rm -f $commit_ID_file

  for SRC in $SEM3D_HOME/src $SYMLAB_SRC
  do
    if [ `cd $SRC; git status -s -uno . | wc -l` -ne 0 ] 
    then

        echo ' '
        echo -e " Local modifications exist in $SRC \n that are not yet committed!"
        TEXT=" Continue anyway? "
        USE_unclean_git=`ask_user_LOGICAL "$TEXT" $USE_unclean_git `

        if ! $USE_unclean_git
        then
            echo ' '
            echo " Please clean up $SRC manually and then re-run this script."
            echo ' '
            exit
        fi

    fi

    echo $SRC >> $commit_ID_file
    echo `cd $SRC; git log | head -1; cd -` | grep commit | awk '{print $1,$2}' >> $commit_ID_file
  
    if $USE_unclean_git
    then
        echo ' with additional uncommitted modifications!' >> $commit_ID_file
    fi
  done


  for li in $SEM3D_HOME/DATA/*
  do
    if test -L "$li"
    then
      ln -s "$li" "${SETUP_DIR}/${dir}/DATA/`basename $li`"
    fi
  done

else
    TEXT=" Do you want to update the directory $dir/src and synchronize with $SEM3D_HOME/src? "
    update_src=`ask_user_LOGICAL "$TEXT" $update_src `

    if $update_src
    then

        if [ `cd $SEM3D_HOME; git status -s -uno | wc -l` -ne 0 ]
        then

            TEXT=" The directory $SEM3D_HOME/src contains modifications that are not yet committed/pushed! Continue anyway? "
            USE_unclean_git=`ask_user_LOGICAL "$TEXT" $USE_unclean_git `

            if ! $USE_unclean_git
            then
                echo ' '
                echo " Please clean up $SEM3D_HOME/src manually and then re-run this script."
                echo ' '
                exit
            fi

        fi

        if test "`$SYMLAB_UTILS/scripts/compare_dirs.sh $dir/src $SEM3D_HOME/src "Only in $dir/src" | grep -v commit_IDs`"
        then

            echo ' '
            echo " The directory $dir/src contains local modifications!"
            echo " Please synchronize $dir/src and $SEM3D_HOME/src manually and then re-run this script."
            echo ' '
            exit

        else
            rm -R ${dir}/src
            cp -RL $SEM3D_HOME/RUNS/RUN_TEMPLATE/src $dir/
            rm -f $commit_ID_file
            for SRC in $SEM3D_HOME/src $SYMLAB_SRC
            do
               echo $SRC >> $commit_ID_file
               echo `cd $SRC; git log | head -1; cd -` | grep commit | awk '{print $1,$2}' >> $commit_ID_file
             
               if $USE_unclean_git
               then
                   echo ' with additional uncommitted modifications!' >> $commit_ID_file
               fi
            done
        fi
    fi

# Directory DATA is not a link any more now
#  if (! test -L $SETUP_DIR/$dir/DATA )
#  then
#    ln -s $SEM3D_HOME/DATA $SETUP_DIR/$dir/DATA
#  fi
fi

if ( test -L $SEM3D_HOME/RUNS/$dir )
then
	rm $SEM3D_HOME/RUNS/$dir
fi
ln -sf `pwd $SETUP_DIR/$dir` $SEM3D_HOME/RUNS/

#cd $SEM3D_HOME/RUNS/$dir
cd "${SETUP_DIR}/${dir}"

dir_name=`basename $PWD`

# Make sure that the input, output and visualization directories exist
# since we skip the MCM setup here, also create DATA
# in DATA, create links to $SYMLAB_DATA_PATH and the Par_file
if [ "$SUB_RUN" = "true" ]
then
    #ln -s "${SETUP_DIR}/INPUT" "INPUT"
    cp -r "${SETUP_DIR}/INPUT" "INPUT"
    ln -s "${SETUP_DIR}/Visualization" "Visualization"
    mkdir -p DATA
    cd DATA/
    for i in $SYMLAB_DATA_PATH/*
    do
       if ! test -L $( basename "$i" )
       then
           ln -sf "$i" .
       fi
    done
    ln -sf "${SETUP_DIR}/DATA/Par_file" "Par_file"
    cd - > /dev/null
    
    # link src directory 
    if test -d "src"; then rm -r "src"; fi
    ln -sf "${SETUP_DIR}/src" "src"

else
    mkdir -p INPUT # for SYM.in, etc.
    mkdir -p Visualization
fi

mkdir -p DATA/FINISHED_CMTS
mkdir -p OUTPUT

#cp Makefile_$MACHINE Makefile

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


# First get information on the model to decide whether we need to call setup_MCM.sh
# skip creating SYM.in for SUBRUNS

TEXT=" Do you want to run SEM3D for a mantle convection model (MCM)?          "
USE_MCM=$( ask_user_LOGICAL "$TEXT" $USE_MCM )

# get the basic runtype, for MCM: 1D, 3D, 3D1D; other models: MODEL
RUN_3D1D=false
if $USE_MCM
then
    TEXT=" Do you want to calculate both 3D- and 1D-MCM wave fields in this job?        "
    RUN_3D1D=$( ask_user_LOGICAL "$TEXT" true )   

    if ( ! "$SUB_RUN" )
    then
        # new version
        called_from_script=true
        ${SYMLAB_SETUP}/SYM_prepare_input.sh "${called_from_script}"
    else 
	echo ''
        echo " *** This is a SEM job in a sub-directory, INPUT copied from \"${SETUP_DIR}\" ***"
	echo ''
    fi

    source "${STD_IDIR}/${STD_IFILE}"   
    MCM_3D=$( grep "MCM_3D" "${STD_IDIR}/${STD_IFILE}" | cut -d "=" -f 2 )

    if [ "$RUN_3D1D" = "true" ]
    then 
        RUN_TYPE="3D1D"
    elif [ "$RUN_3D1D" = "false" ] && [ "$MCM_3D" = "true" ] 
    then
        RUN_TYPE="3D"
    elif [ "$RUN_3D1D" = "false" ] && [ "$MCM_3D" = "false" ]
    then
        RUN_TYPE="1D"
    fi

else 
    RUN_3D1D=false
    RUN_TYPE="MODEL"
fi


# Now get general information on the run
# LE LE
TEXT=" Please specify the job                               (mesher/solver/both) "
job=`ask_user_NUM-CHAR "$TEXT" $job `
if [ $job != "both" -a $job != "mesher" -a $job != "solver" ]
then 
   echo "   *** Not a valid input for job! ***"
   exit
fi

# if using a subrun, it might be easier to save and reuse the mesh under DATABASES_MPI
if [ "$SUB_RUN" == "true" ] && [ "$job_type" == "solver" ]  
then 
    echo "  SUBRUN \"true\" and job is \"solver\": DATABASES_MPI will be reused"
fi

	
TEXT=" Please specify the job_type              (--inter-active/-i/--batch-job/-b) "
job_type=`ask_user_NUM-CHAR "$TEXT" $job_type `

if [ $job_type != "-b" -a $job_type != "-i" -a $job_type != "--batch-job" -a $job_type != "--inter-active" ]
then 
   echo "   *** Not a valid input for job_type! ***"
   exit
fi


TEXT=" Please specify, which version of MPI should be used            (IBM/INTEL) "
export MPI_VERSION=`ask_user_NUM-CHAR "$TEXT" $MPI_VERSION `
source $SYMLAB_SU_SCRIPTS/setup_MPI.sh

# LE end


case $job in
      mesher) executable=xmeshfem3D
		;;
      solver) executable=xspecfem3D
		;;
      both)   executable=xmeshfem3D
		;;
esac


if ( ! "$SUB_RUN" ) 
then
TEXT=" Please specify the create_Par_file_type ('d'=default / 'e'=extended / 's'=short) "
create_Par_file_type=`ask_user_NUM-CHAR "$TEXT" $create_Par_file_type `

if [ x$create_Par_file_type != x"s" -a x$create_Par_file_type != x"d" -a x$create_Par_file_type != x"e" ]
then 
   echo "    *** Not a valid input for create_Par_file_type! ***"
   exit
fi


# Now start script to create the SEM3D Par_file
$SEM3D_HOME/utils/SYMLab/create_SEM_Par_file.sh $dir_name $create_Par_file_type $USE_MCM

# only continue if Par_file correctly created 
if [ $? -ne 0 ]
then 
   echo "    *** Error from \"${SEM3D_HOME}/utils/SYMLab/create_SEM_Par_file.sh\", exit. ***"
   exit
fi

fi # if ( ! "$SUB_RUN" )




 
# Now add CMTFILES to the DATA directory
add_event=true #'y'
NCMT=1

NUMBER_SIM_RUNS=$( "${SEM3D_HOME}/utils/SYMLab/get_SEM_Par_file_value.sh" NUMBER_OF_SIMULTANEOUS_RUNS )
echo ''
echo " *** NUMBER_OF_SIMULTANEOUS_RUNS in Par_file = ${NUMBER_SIM_RUNS}"
echo ''

# for 3D1D runs check that NUMBER_SIM_RUNS is mod 2 = 0
#if [ "$RUN_3D1D" = "true" ] && [ ! $(( $NUMBER_SIM_RUNS % 2 )) == 0 ]  
#then
#    echo "    *** NUMBER_OF_SIMULTANEOUS_RUNS is an odd number, 3D1D run is not possible ***"
#    echo ''
#    exit
#elif [ "$RUN_3D1D" = "true" ]
if [ "$SUB_RUN" = "true" ]
then 
    echo " SUB_RUN, NUMBER OF CMTs LIMITED TO NUMBER_OF_SIMULTANEOUS_RUNS = ${NUMBER_SIM_RUNS}*n " 
    echo ''
fi

# ask about using a catalog to facilitate computing larger event sets
catalog_retrieval=" Do you want to use a .ini-catalog to get CMT files,\
 or create one if not existing yet"
USE_CATALOG=`ask_user_LOGICAL "${catalog_retrieval}" true`
    echo''   
 
if [ "$USE_CATALOG" = "true" ]
then
       if [ "$SUB_RUN" = "true" ]; then CATALOG_DIR="${SETUP_DIR}"; else CATALOG_DIR="$(pwd -P)"; fi
       
       # check that .ini catalog exists and is unique in path ${SETUP_DIR}
       shopt -s nullglob  # this allows globbing in next line to yield also empty arrays
       ini_files=( ${CATALOG_DIR}/*.ini )
       
       if [ ${#ini_files[@]} -eq 0 ]
       then
           echo " Error! No .ini-catalog yet available in ${CATALOG_DIR}"
           
           CREATE_CATALOG=$( ask_user_LOGICAL " Create an .ini-catalog from CMT_DATABASE?" false )
           echo ''

           if [ ! "$CREATE_CATALOG" = "true" ]
           then 
               echo " Abort setup_SEM_job, catalog needed here"
               exit 66 
           fi
          
           # create an event catalog from within this setup script 
           CATALOG_NAME=$( ask_user_NUM-CHAR " Propose a file name for the catalog: " "catalog.ini" ) 
           echo ''
           #source "${STD_IDIR}/SYM.in" # get variable $MCM_MODEL          
           from_script=true       
           ${SEM3D_HOME}/utils/SYMLab/create_event_catalog.sh "DATA/CMT_DATABASE" "${CATALOG_NAME}" \
                                                           "${MCM_MODEL}" "my_comment" \
                                                           "${from_script}"
           
           # make sure that catalog is correctly addressed 
           if [ "$SUB_RUN" = "true" ]; then mv "${CATALOG_NAME}" "${CATALOG_DIR}/${CATALOG_NAME}"; fi
           CATALOG_NAME=( ${CATALOG_DIR}/*.ini )
            
       elif [ ${#ini_files[@]} -gt 1 ]
       then
           echo " Error! More than one .ini-catalog or file in ${CATALOG_DIR}"
           exit 67
       elif [ "$(awk 'NR==1 {print; exit}' ${ini_files})" != "[META]" ]
       then 
           echo " First line and section in .ini-catalog must be \"[META]\""
           exit 68 
       else
           CATALOG_NAME="${ini_files[0]}"
       fi
      
       echo " Use .ini-catalog: ${CATALOG_NAME} "
       echo ''
       echo ''


       TEXT=" How many solver runs with NUMBER_OF_SIMULTANEOUS_RUNS = ${NUMBER_SIM_RUNS}?"
       NUM_SOLVER_RUNS=$( ask_user_NUM-CHAR "${TEXT}" "1" )    
       NCMT=$(( ${NUM_SOLVER_RUNS} * ${NUMBER_SIM_RUNS} ))
   
       if [ "$RUN_3D1D" = "true" ]
       then
           echo " NOTE: 3D1D RUNS active, solver runs might take about 80% more time! "
           run_type="3D1D"            
       else
           if [ "$USE_MCM" = "true" ] && 
           [ "$( grep "MCM_3D" "./${STD_IDIR}/${STD_IFILE}" | awk '{print $3}' )" = "false" ] 
           then
               run_type="1D"
           else 
               run_type="3D"
           fi
       fi        
       
       echo " Simulate ${NCMT} earthquakes in this job" 
 
       "${SEM3D_HOME}/utils/SYMLab/get_CMTSOLUTION_from_catalog.sh" "${CATALOG_DIR}" "${NCMT}" \
                                                                 "${CATALOG_NAME}" "${run_type}" 

       if [ $? -eq 0 ]
       then 
           echo " CMTSOLUTIONS RETRIEVED FROM CATALOG"
       else
           echo "${SEM3D_HOME}/utils/SYMLab/get_CMTSOLUTION_from_catalog.sh failed for some reason"
           exit
       fi 

else
        # first exclude catalog usage in batch script
        CATALOG_NAME=false

	while ( "$add_event" )
	do

	#NCMT=$(($NCMT+1)) # now we check how many CMTSOLUTION files do already exist in DATA/
	$SEM3D_HOME/utils/SYMLab/get_CMTSOLUTION.sh
	NCMT=$( ls DATA/CMTSOLUTION?* | wc -l )

        TEXT=" Do you want to add another source? "
        add_event=`ask_user_LOGICAL "$TEXT" true `

        if [ $(( ${NCMT} % ${NUMBER_SIM_RUNS} )) != 0 ]
	then
		echo "NUMBER_OF_SIMULTANEOUS_RUNS = ${NUMBER_SIM_RUNS}, please add another CMT file" 
		add_event=true
        fi
        done

fi

TEXT=" Do you want to set the half duration of all sources to 0.0? "
set_hdur=`ask_user_LOGICAL "$TEXT" $set_hdur `

CMTS=( DATA/CMTSOLUTION_* )
if $set_hdur
then

	for icmt in "${CMTS[@]}" "DATA/CMTSOLUTION"
	do

		vi -e -s -c '4s/[1-9]/0/g' -c 'x' "$icmt"

	done

	grep 'half duration' "${CMTS[@]}" "DATA/CMTSOLUTION"

fi


# STATIONS file
if [ "$USE_CATALOG" == "true" ]
then
    echo ''
    TEXT="  Do you want to use the catalog ${CATALOG_NAME} to retrieve the STATIONS file?  "
    get_stat_catalog=$( ask_user_LOGICAL "$TEXT" true )
    echo ''
else 
    get_stat_catalog=false	
fi

# now get the correct STATIONS file
if [ "$get_stat_catalog" = "true" ]
then
    $SEM3D_HOME/utils/SYMLab/get_STATIONS_from_catalog.sh "$dir" "$CATALOG_NAME"
else    
    $SEM3D_HOME/utils/SYMLab/get_STATIONS.sh "$dir"
fi



# get CMT filenames to array
declare -a CMT_NAMES

for ((i=0; i<${#CMTS[@]}; i++))
do
  CMT_NAMES[${i}]=$( basename "${CMTS[${i}]}" )
done

#CMTSOLUTION=`basename $(ls DATA/CMTSOLUTION_* | sed -n 1p)`

## The checking for LOCAL_PATH is now done in check_and_submit.sh

## The checking for OUTPUT_seismograms* is now done in check_and_submit.sh

case $job_type in
        -b|--batch-job)
	      nproc=`$SEM3D_HOME/utils/SYMLab/get_SEM_nproc.sh`

        ${SEM3D_HOME}/utils/SYMLab/create_batch_script.sh $jobfile $dir_name $nproc $job \
                                                     $CATALOG_NAME $SUB_RUN $RUN_TYPE # NCMT>1 multiple source in one run
        ;;
esac


# check for correct input file for ACTA runs
DO_ACTA=$( grep "export DO_ACTA=" "$jobfile" | sed -s "s/.*=//") # should be "y" or "n"
ACTA_input="${STD_IDIR}/run_ACTA-Py.in"

if [ "$DO_ACTA" = "y" ] && [ -f "${ACTA_input}" ]
then
    # for subruns, try to get the correct directories in input files   
    if [ "$SUB_RUN" = "true" ] && [ "$RUN_3D1D" = "true" ]
    then
	sed -i "s|base_dir=.*|base_dir=$SETUP_DIR|g" "$ACTA_input"
        sed -i "s|dir_1D=.*|dir_1D=$dir|g" "$ACTA_input"
        sed -i "s|dir_3D=.*|dir_3D=$dir|g" "$ACTA_input"

    elif [ "$SUB_RUN" = "true" ] && [ "$RUN_3D1D" = "false" ] 
    then
        sed -i "s|dir_$RUN_TYPE=.*|dir_$RUN_TYPE=$dir|g" "$ACTA_input"
        echo ''
	echo "  ACTA run activated for RUN_TYPE \"${RUN_TYPE}\""
	echo "  Please manually define the directory with seismograms to cross-correlate"
    fi  

    if [ "$SUB_RUN" = "false" ]  
    then
        echo " Why do you already have ${ACTA_input}? Exit!"
        exit
    fi

# ACTA run requested, but no ACTA inputfile found 
elif [ "$DO_ACTA" = "y" ] && [ ! -f "${ACTA_input}" ]
then
    echo ''	
    echo "  No ACTA-Py input file found for \"${ACTA_input}\""
  
    # for normal runs in this case copy the input file from ACTA dir 
    if [ "$SUB_RUN" = "false" ] && [ -f "${ACTA_HOME}/${ACTA_input}.default" ]
    then
        cp "${ACTA_HOME}/${ACTA_input}.default" "${ACTA_input}"
	echo "  Copied \"${ACTA_HOME}/${ACTA_input}.default\" to \"${ACTA_input}\""
        sed -i "s|base_dir=.*|base_dir=$SEM_RUNS/$dir|g" "$ACTA_input"
	sed -i "s|dir_1D=.*|dir_1D=''|g" "$ACTA_input"
	sed -i "s|dir_3D=.*|dir_3D=''|g" "$ACTA_input"

    # for subruns, in case the ACTA input can not be found, abort
    elif [ "$SUB_RUN" = "true" ]	
    then 
	echo "  Error: Sub-run active, but can not find ACTA input under \"${ACTA_input}\""
        echo "  Include \"${ACTA_input}\" in the base directory and recreate the current job"
	exit 
    fi
fi

if [ "$DO_ACTA" = "y" ]
then
    # now check the ACTA input file again
    DEFAULT='vi'
    echo ''
    echo "*** Please check the ACTA-Py input file \"${ACTA_input}\" directly!     ***"
    edit_cmd=`ask_user_NUM-CHAR " *** Please enter the editor command to use! " vi`
    $edit_cmd "${ACTA_input}"
    echo ''
    sleep 1
fi

# update catalog status of CMT files
if [ "$USE_CATALOG" = "true" ]
then
    printf -v "CMT_NAMES" '%s,' "${CMT_NAMES[@]}" 
    python "${SEM3D_HOME}/utils/SYMLab/handle_event_catalog.py" \
           -f "${CATALOG_NAME}" --cmts "${CMT_NAMES%,}" \
	   -u "update_catalog_directory" -s "$(pwd -P)"

    echo ''
    echo "***In case, use this to revert submission status (e.g. when deleting and recreating the directory):"
    #echo " python \"${SEM3D_HOME}/utils/SYMLab/handle_event_catalog.py\" -f \"${CATALOG_NAME}\" --cmts \"${CMT_NAMES%,}\" -u \"update_catalog_status\" -s \"idle\" -m" 
    echo " python \"${SEM3D_HOME}/utils/SYMLab/handle_event_catalog.py\" -f \"${CATALOG_NAME}\" --cmts \"${CMT_NAMES%,}\" -u \"update_catalog_directory\" -s \"$(pwd -P)\" -m" 
fi

echo ''
echo " *** SETUP script $0 ready"
echo ''

if [ "$CHECK_AND_SUBMIT" = "false" ]
then
    echo ''	
    echo " DRY RUN, JOB WILL NOT BE SUBMITTED"
    echo " TO SUBMIT USE:"
    echo "    ${SEM3D_HOME}/utils/SYMLab/check_and_submit.sh ${job} ${job_type} true true ${jobfile}"
    echo ''	
else
    $SEM3D_HOME/utils/SYMLab/check_and_submit.sh $job $job_type $do_configure_SEM3D $do_make_SEM3D $jobfile  #$src_version
fi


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

cd "$cur_dir"
