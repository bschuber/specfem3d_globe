#!/bin/bash

dir=$1

ev=`echo $dir | sed 's/.*_\([a-Z]*\)_\([0-9]*\)/\1_\2/'`

echo ''
echo 'Please wait and enter password'
echo ''

ssh bernhard@sshproxy.geophysik.uni-muenchen.de "if ! test -d DATA/SIM_MCM/$ev; then mkdir -v DATA/SIM_MCM/$ev; fi; mkdir -v DATA/SIM_MCM/$ev/$dir"

cd $SEM3D_HOME/RUNS/$dir

echo ''
echo 'Please wait and enter password'
echo ''

scp -r *_FILES check_input.log seismograms bernhard@sshproxy.geophysik.uni-muenchen.de:DATA/SIM_MCM/$ev/$dir/

cd -

