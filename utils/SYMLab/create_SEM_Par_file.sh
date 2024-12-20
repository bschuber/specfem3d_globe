#!/bin/bash

function create_SEM_Par_file {

stat=1

type=$2

case $2 in '')
type=s  # default
;;
esac

name=$1

USE_MCM=${3:-false}

Pfile_default=$SEM3D_HOME/DATA/Par_file_default
Pfile=DATA/Par_file_$name

# Get the defaults!

$SEM3D_HOME/utils/SYMLab/create_SEM_Par_file_defaults.sh $Pfile_default Par_file_defaults_tmp.sh

source Par_file_defaults_tmp.sh

rm Par_file_defaults_tmp.sh


#LOCAL_PATH=$SEM_LOCAL_PATH/${name}_LOCAL_PATH/


echo ""
echo "            *** CREATE SEM Par_file!  ***         "

#case $2 in
#         -e|--extended) type=e
#         ;;
#esac

if [ x$type == xd ]
then

echo ""
echo "*** Using default values ***"

# do nothing -> defaults are taken


elif [ x$type == xs ]
then
echo ""
echo "*** Short version ***"

echo ""
echo "NCHUNKS = 6"
echo ""
    
  #DEFAULT=$NEX_XI
  #read -p "Number of elements per chunk (1 direction)?                    [$DEFAULT] " NEX_XI
  #        case $NEX_XI in '') NEX_XI=$DEFAULT;esac

  NEX_XI=`ask_user_NUM-CHAR " Number of elements per chunk (1 direction)? " $NEX_XI`
  NEX_ETA=$NEX_XI
	  
  #DEFAULT=$NPROC_XI
  #read -p "Number of processors per chunk (1 direction)?                  [$DEFAULT] " NPROC_XI
  #        case $NPROC_XI in '') NPROC_XI=$DEFAULT;esac
  NPROC_XI=`ask_user_NUM-CHAR " Number of processors per chunk (1 direction)? " $NPROC_XI`
  NPROC_ETA=$NPROC_XI

  #DEFAULT=$MODEL
  #read -p "Model to be used for simulations?                              [$DEFAULT] " MODEL
  #        case $MODEL in '') MODEL=$DEFAULT;esac
  MODEL=`ask_user_NUM-CHAR " Model to be used for simulations? " $MODEL`

  if [ $ATTENUATION == '.false.' ]; then DEFAULT=false; else DEFAULT=true; fi
  #read -p "Use attenuation?                                               [$DEFAULT] " flag
  #        case $flag in y) ATTENUATION=.true.; ;; esac
  #        case $flag in n) ATTENUATION=.false.; ;; esac
  ATTENUATION=`ask_user_LOGICAL " Use attenuation? " $DEFAULT`

  if $USE_MCM
  then
    source $STD_IDIR/SYM.in
    MODEL='MCM'
    ATTENUATION=$MCM_ATTENUATION
  fi

  ATTENUATION='.'$ATTENUATION'.'

 #DEFAULT=$RECORD_LENGTH_IN_MINUTES
  #read -p "Give record length of seismograms in minutes ?                 [$DEFAULT] " RECORD_LENGTH_IN_MINUTES
  #        case $RECORD_LENGTH_IN_MINUTES in '') RECORD_LENGTH_IN_MINUTES=$DEFAULT;esac
  RECORD_LENGTH_IN_MINUTES=${RECORD_LENGTH_IN_MINUTES%.d0}
  RECORD_LENGTH_IN_MINUTES=`ask_user_NUM-CHAR " Give record length of seismograms in minutes ? " $RECORD_LENGTH_IN_MINUTES`
  RECORD_LENGTH_IN_MINUTES=`printf $RECORD_LENGTH_IN_MINUTES'.d0'`

  #DEFAULT=$LOCAL_PATH
  if [ x$MACHINE == x$MACHINE_TETHYS_2G ]
  then	
      LOCAL_PATH=$SEM_LOCAL_PATH
  fi
  #read -p " Use LOCAL_PATH=$LOCAL_PATH?                             [y] " flag
  flag=`ask_user_LOGICAL " Use LOCAL_PATH=$LOCAL_PATH? " true`
        if ! $flag
        then
            LOCAL_PATH=`ask_user_NUM-CHAR " Give LOCAL_PATH! " `
	fi

  # for embarrassingly parallel runs in case of differnt source	
  NUMBER_OF_SIMULTANEOUS_RUNS=`ask_user_NUM-CHAR " Number of simultaneous runs when using >1 earthquakes ()? " 1`
  if [ "$NUMBER_OF_SIMULTANEOUS_RUNS" -gt 1  ]
  then 
	  BROADCAST_SAME_MESH_AND_MODEL=".true."
  fi

fi


# Create temporary sed script to modify the default Par_file
for i in `awk '/=/ && /^[^#]/ {print $1}' DATA/Par_file_default`; 
do
  awk '/^'$i'/ {print "/^'$i' / s|@'$i'|'`eval echo '$'$i`'|"}' DATA/Par_file_default ;
done > tmp.sed

# Create temporary Par_file.in 
sed  '/^[^#]/ s/\([^ ]*\)\([ ]*\)= [^# ]*/\1\2= @\1/' $Pfile_default > $Pfile

# Modify file with the newly set variables via the sed script
sed -i -f tmp.sed $Pfile

rm tmp.sed


if [ x$type == xe ]
then

  echo ""
  echo "*** Full version ***"
  echo ""

  DEFAULT='vi'
  echo "*** Please edit the Par_file directly!     ***"
  #read -p "*** Please enter the editor command to use! " edit_cmd
  #  case $edit_cmd in '') edit_cmd=$DEFAULT;esac
  edit_cmd=`ask_user_NUM-CHAR " *** Please enter the editor command to use! " vi`
  $edit_cmd $Pfile
   
fi


#recode UTF-8..ASCII $Pfile

echo ""
echo "*** Please check new Par_file! ***"

read -n 1 -p "Hit any key to continue! " dummy

echo ""

more $Pfile

TEXT="Par_file ok? "
flag=`ask_user_LOGICAL "$TEXT" true `

if  $flag
then
cp $Pfile DATA/Par_file
echo ""
echo ""
echo "*** New Par_file created and copied to DATA/Par_file! ***"
echo ""
return 0
else
echo ""
echo "*** Please edit and correct Par_file!     ***"
#read -p "*** Please enter the editor command to use! " edit_cmd
edit_cmd=`ask_user_NUM-CHAR " *** Please enter the editor command to use! " vi`
echo ""
$edit_cmd $Pfile
cp $Pfile DATA/Par_file
echo ""
echo "*** New Par_file created and copied to DATA/Par_file! ***"
echo ""
return 0
fi
}

create_SEM_Par_file $1 $2 $3
