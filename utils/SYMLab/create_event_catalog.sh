#!/bin/bash
###
# create a .ini file from a list of CMTSOLUTION files 
# this can be used to document computed events for a given model
###

dir="$1"  # directory with CMTSOLUTION files
outfile="$2"  # name output file
model="$3"  # include a name for the model
comment="$4"
from_script="$5"

if [ $# -lt 4 ]
then
    echo " 4 arguments required: directory(with CMTs), outfile, modelname, comment to add"
    echo " Argument 5 can be set to true to set up the other arguments safely" \ 
         " e.g. when called from another script "
    exit
fi

run_dir=$( pwd )


shopt -s nullglob # allow globbing to yield empty arrays
if [ "$from_script" = "true" ]
then  
	CMT_dir=${SEM3D_HOME}/DATA/CMT_DATABASE/

	adirs=`find DATA/CMT_DATABASE/  -maxdepth 1 -mindepth 1 -type d`;

	echo ''
	echo '   FIND directory with CMT files from which the catalog is created'
	echo ''
	echo '   Following sub-directories are available in local database:'
	echo ''

	counter=1;
	for i in ${adirs[@]}
	do

	SUB_DIR[$counter]=`basename $i`
        files=(${CMT_dir}/${SUB_DIR[$counter]}/CMTSOLUTION*)              

	echo ''
	echo "           ${counter} ${SUB_DIR[$counter]}"
	echo "                      NR_EVENTS: ${#files[@]}"
	echo ''

	counter=$[$counter+1];
	done

	echo ''
	read -p '   Choose one of the directories by corresponding number (0 for the main directory CMT_DATABASE)! ' SB_NR

        if [ ! -d "${CMT_dir}/${SUB_DIR[$SB_NR]}" ]
        then 
            echo ''
            echo "  ${CMT_dir}/${SUB_DIR[$SB_NR]} is no valid CMT directory "; exit 
        fi         

	dir="${CMT_dir}/${SUB_DIR[$SB_NR]}/"
        model=$( ask_user_NUM-CHAR " Model name for catalog: " "$model" )
	comment=$( ask_user_NUM-CHAR " Comment to add in catalog meta data: " "$comment" )
	outfile=$( ask_user_NUM-CHAR " Catalog file name: " "$outfile" )

fi

# check if directory is given
if [ ! -d "$dir" ]
then
    echo " No CMTSOLUTION file directory given in input"
    exit 1 
fi
# check if we would overwrite $outfile
if [ -f "$outfile" ]
then
    echo " Catalog already exists, do not overwrite and exit! "
    exit 2
fi


# change to CMT directory and start creating the catalog
cd "$dir"

files=(CMTSOLUTION*)
date=$(date '+%Y-%m-%dT%H:%M:%SZ')

# default name .ini catalogue
if [ -n "$outfile" ]
then
    CMT_FILE="${run_dir}/${outfile}"
else
    CMT_FILE="CMT_event_catalogue.ini"
    echo "Use standard naming for output file: ${CMT_FILE}"
fi

# check whether that file already exists
if [ ! -f "$CMT_FILE" ]
then
    touch "$CMT_FILE"
else
    echo "File ${CMT_FILE} already exist, please rm or choose another name"
    cd -
    exit 2
fi

echo "[META]"                                                     >> "$CMT_FILE"
echo "JOB = \"${comment}\""   >> "$CMT_FILE"
echo "NR_EVENTS = ${#files[@]}"                                   >> "$CMT_FILE"
if [ -n "$model" ]
then
    echo "MODEL = \"${model}\""                                   >> "$CMT_FILE"              
fi
echo "CMT_SRC = \"$( pwd -P ${dir} )\""                           >> "$CMT_FILE"
echo "STATION_SRC = "                                             >> "$CMT_FILE"
echo ""                                                           >> "$CMT_FILE"

for f in ${files[@]}
do
    echo "[${f}]"                                                 >> "$CMT_FILE"
    echo "directory = None"                                       >> "$CMT_FILE"
    echo "status = idle"                                          >> "$CMT_FILE"
    echo "time_status = ${date}"                                  >> "$CMT_FILE"
    echo "submitted = None"                                       >> "$CMT_FILE"
    echo "time_submitted = ${date}"                               >> "$CMT_FILE"  
    echo "finished = None"                                        >> "$CMT_FILE"
    echo "time_finished = ${date}"                                >> "$CMT_FILE"  
    echo "ACTA_run = false"                                       >> "$CMT_FILE"  
    echo ""                                                       >> "$CMT_FILE"  

done  

cd -
