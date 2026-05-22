#!/bin/bash

job=$2

cd $SEM_HOME/RUNS/$1

echo ''
echo ''

read -p  ' Checking if mesher finished correctly (Hit return)'

echo ''
echo ''

tail OUTPUT_FILES/output_mesher.txt

echo ''
echo ''

read -p  ' Checking if solver finished correctly (Hit return)'

echo ''
echo ''

tail OUTPUT_FILES/output_solver.txt

echo ''
echo ''

read -p  ' Checking last_complete seismograms (Hit return)'

#grep even OUTPUT_FILES/*_last_complete > OUTPUT_FILES/even.txt

cat OUTPUT_FILES/last_complete_even

echo ''

#read -p  ' Checking if last_complete is "oddd" (Hit return)'

#grep oddd OUTPUT_FILES/*_last_complete > OUTPUT_FILES/oddd.txt 

cat OUTPUT_FILES/last_complete_oddd

echo ''
#echo ''

#read -p  ' Checking if seismograms are still available in $LTMP (Hit return)'

#ls $LTMP/$1/*sem*

echo ''
echo ''
echo ' Finished!'

cd -

