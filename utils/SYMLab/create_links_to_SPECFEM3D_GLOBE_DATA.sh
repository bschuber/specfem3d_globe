#!/bin/bash

SPECFEM3D_GLOBE_DATA_PATH_in=$1

for i in `find $SPECFEM3D_GLOBE_DATA_PATH_in -mindepth 1 -maxdepth 1 -type d`
do
    ln -sf $i $SEM3D_HOME/DATA/
done

