#!/bin/bash


if [ `shell_scripts/get_SEM_Par_file_value.sh SAVE_ALL_SEISMOS_IN_ONE_FILE`  == .false. ]
then
    if [ `shell_scripts/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_ASCII_TEXT` == .true. ] || 
     [ `shell_scripts/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_SAC_ALPHANUM` == .true. ] ||
     [ `shell_scripts/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_SAC_BINARY` == .true. ]
    then
        echo .true.
    else
        echo .false.
    fi
else
    echo .false.
fi


    
