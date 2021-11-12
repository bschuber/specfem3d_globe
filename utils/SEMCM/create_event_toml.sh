#!/bin/bash
###
# create a toml file from a list of CMTSOLUTION files 
# this can be used to document computed events for a given model
###

dir="$1"; shift # directory with CMTSOLUTION files
outfile="$1"; shift # name output file
model="$1"; shift # include a name for the model

# check if directory is given
if [ ! -n "$dir" ]
then
    echo "No CMTSOLUTION file directory given in input"
    exit 1 
fi

cd "$dir"

files=(CMTSOLUTION*)
date=$(date '+%Y-%m-%dT%H:%M:%SZ')

# default name .toml catalogue
if [ -n "$outfile" ]
then
    CMT_FILE="$outfile"
else
    CMT_FILE="CMT_event_catalogue.toml"
    echo "Use standard naming for output file: ${CMT_FILE}"
fi

# check whether that file already exists
if [ ! -f "$CMT_FILE" ]
then
    touch "$CMT_FILE"
else
    echo "File ${CMT_FILE} already exist, please rm or choose another name"
    exit 2
fi

echo "# CMT EVENT CATALOGUE FOR SOLA_D20 MODEL TOMOGRAPHIC MODEL" >> "$CMT_FILE"
echo "NR_EVENTS = ${#files[@]}"                                   >> "$CMT_FILE"
if [ -n "$model" ]
then
    echo "MODEL = \"${model}\""                                  >> "$CMT_FILE"              
fi
echo ""                                                           >> "$CMT_FILE"

for f in ${files[@]}
do
    echo "[${f}]"                                                 >> "$CMT_FILE"
    echo "submitted_1D = false"                                   >> "$CMT_FILE"
    echo "submitted_3D = false"                                   >> "$CMT_FILE"
    echo "time_submitted_1D = ${date}"                            >> "$CMT_FILE"  
    echo "time_submitted_3D = ${date}"                            >> "$CMT_FILE"  
    echo "finished_1D = false"                                    >> "$CMT_FILE"
    echo "finished_3D = false"                                    >> "$CMT_FILE"
    echo "time_finished_1D = ${date}"                             >> "$CMT_FILE"  
    echo "time_finished_3D = ${date}"                             >> "$CMT_FILE"  
    echo "ACTA_run = false"                                       >> "$CMT_FILE"  
    echo ""                                                       >> "$CMT_FILE"  

done  

cd -
