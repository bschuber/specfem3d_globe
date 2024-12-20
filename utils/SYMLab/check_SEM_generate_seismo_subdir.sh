#!/bin/bash


if [ x`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh SAVE_ALL_SEISMOS_IN_ONE_FILE`   == x.false. ]
then
    if [ x`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_ASCII_TEXT`  == x.true. ] || 
     [ x`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_SAC_ALPHANUM`  == x.true. ] ||
     [ x`$SEM3D_HOME/utils/SYMLab/get_SEM_Par_file_value.sh OUTPUT_SEISMOS_SAC_BINARY`    == x.true. ]
    then
        echo .true.
    else
        echo .false.
    fi
else
    echo .false.
fi


    
