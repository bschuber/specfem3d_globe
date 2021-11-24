#!/bin/bash
###
# create a .ini file from a list of CMTSOLUTION files 
# this can be used to document computed events for a given model
###

dir="$1"  # directory with CMTSOLUTION files
outfile="$2"  # name output file
model="$3"  # include a name for the model
comment="$4"

if [ $# -ne 4 ]
then
    echo "Arguments required are: directory(with CMTs), outfile, modelname, comment to add"
    exit
fi

run_dir=$( pwd )

# check if directory is given
if [ ! -n "$dir" ]
then
    echo "No CMTSOLUTION file directory given in input"
    exit 1 
fi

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
echo ""                                                           >> "$CMT_FILE"

for f in ${files[@]}
do
    echo "[${f}]"                                                 >> "$CMT_FILE"
    echo "status = idle"                                          >> "$CMT_FILE"
    echo "submitted = None"                                       >> "$CMT_FILE"
    echo "time_submitted_1D = ${date}"                            >> "$CMT_FILE"  
    echo "time_submitted_3D = ${date}"                            >> "$CMT_FILE"  
    echo "finished = None"                                        >> "$CMT_FILE"
    echo "time_finished_1D = ${date}"                             >> "$CMT_FILE"  
    echo "time_finished_3D = ${date}"                             >> "$CMT_FILE"  
    echo "ACTA_run = false"                                       >> "$CMT_FILE"  
    echo ""                                                       >> "$CMT_FILE"  

done  

cd -
