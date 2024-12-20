#!/bin/bash

job=$2

cd $SEM3D_HOME/RUNS/$1

echo ''
echo ''

read -p  ' Checking if mesher finished correctly (Hit return)'

echo ''
echo ''

tail OUTPUT/output_mesher.txt

echo ''
echo ''

read -p  ' Checking if solver finished correctly (Hit return)'

echo ''
echo ''

tail OUTPUT/output_solver.txt

echo ''
echo ''

read -p  ' Checking last_complete seismograms (Hit return)'

#grep even OUTPUT/*_last_complete > OUTPUT/even.txt

cat OUTPUT/last_complete_even

echo ''

#read -p  ' Checking if last_complete is "oddd" (Hit return)'

#grep oddd OUTPUT/*_last_complete > OUTPUT/oddd.txt 

cat OUTPUT/last_complete_oddd

echo ''
#echo ''

#read -p  ' Checking if seismograms are still available in $LTMP (Hit return)'

#ls $LTMP/$1/*sem*

echo ''
echo ''
echo ' Finished!'

cd -

