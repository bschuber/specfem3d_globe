#!/bin/bash
# retrieve CMTSOLUTIONS from a .ini-file that was created 
# by SEM3D/utils/SYMLab/create_event_catalog.sh
# CMTSOLUTIONS are copied to ${dir} where the catalog .ini-file exists
# $1= directory path; $2= number of CMTSOLUTIONS to copy; $3= catalog file;
# $4= input for python script to handle catalog, should be "1D" "3D" or "3D1D" 
### 

set -e 

dir="$1"
NCMT="$2"
catalog="$3"
run_type="$4"

echo ''
echo '            *** GET CMTSOLUTION FROM CATALOG***   '  

CMT_dir=${SEM3D_HOME}/DATA/CMT_DATABASE/
cur_dir=$( pwd )

echo ' Make sure to get the correct database:'

adirs=$( find DATA/CMT_DATABASE/  -maxdepth 1 -mindepth 1 -type d )

echo ''
echo '   Following sub-directories are available in local database:'
echo ''

counter=1;
for i in ${adirs[@]}
do

        SUB_DIR[$counter]=`basename $i`

        echo ''
        echo '          '$counter ${SUB_DIR[$counter]}
        echo ''

counter=$[$counter+1];
done

CMT_SRC=$( grep 'CMT_SRC' ${catalog} | awk '{print $3}' | tr -d "\'\"" )
echo ''
echo "  CMT_SRC in \"${catalog}\" is \"${CMT_SRC}\"   "   
read -p '   Choose the directory corresponding to the input catalog by corresponding number! ' SB_NR



CMT_dir="${CMT_dir}/${SUB_DIR[$SB_NR]}"
CMT_dirname=$( echo "$(cd "$(dirname "${CMT_dir}")" && pwd -P)/$(basename ${CMT_dir})" )

echo "${CMT_dirname}"
echo "${CMT_SRC}"

if [ "${CMT_dirname}" != "${CMT_SRC}" ]
then
    echo ''
    echo "  *** WARNING: ${SUB_DIR[$SB_NR]}" is not the directory in "${CMT_SRC}!!!"
    echo ''
    cont=$( ask_user_LOGICAL " Want to continue and get undefined behaviour?" false )
    if [ "$cont" == "false" ]; then exit 1; fi
fi


# get CMT file names from catalog
CMT_files=($( python "${SEM3D_HOME}/utils/SYMLab/handle_event_catalog.py" \
             -f "${catalog}" -n "${NCMT}" \
             -u "get_CMTSOLUTIONS_2_submit" -s "${run_type}" )) 
       

 
for CMT in ${CMT_files[@]}
do
   cp "${CMT_dir}/`basename ${CMT}`" DATA/

   echo ''
   echo " *** Copied ${CMT} to DATA/ *** "

done




