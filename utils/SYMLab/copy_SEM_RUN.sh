#!/bin/bash

BASEDIR_IN=$1

NAME_IN=$2

BASEDIR_COPY=$3

NAME_COPY=$4

MODEL=$5

QSUB_NAME_IN=$6

QSUB_NAME_COPY=$7


INDIR=$BASEDIR_IN/$NAME_IN
COPYDIR=$BASEDIR_COPY/$NAME_COPY


mkdir -p $COPYDIR

#cp -RLv $SEM_HOME/RUNS/RUN_TEMPLATE $COPYDIR
#rsync -rcptuLv --exclude=\.svn --exclude=DATA --exclude=DATA $SEM_HOME/RUNS/RUN_TEMPLATE/* $COPYDIR

rsync -rcptuLv --exclude=\.git --exclude=DATA --exclude=DATA --exclude=DATABASES_MPI/ --exclude=OUTPUT_FILES $INDIR/* $COPYDIR

rm -Rf $COPYDIR/DATA

for i in $INDIR/DATA  $INDIR/job_run_SEM3D*
do

	cp -Rv $i $COPYDIR/

done

cur_dir=`pwd`

if [ $? -eq 0 ]
then
	cd $COPYDIR

	ln -s $SEM_HOME/DATA .
	mkdir -p OUTPUT_FILES
	rm -f log-files/*

	cdir=`pwd`

	for i in job_SEM_*
	do
		ersetzt_in $i $NAME_IN $NAME_COPY

		ersetzt_in $i $BASEDIR_IN $BASEDIR_COPY

		ersetzt_in $i $QSUB_NAME_IN $QSUB_NAME_COPY

	done

	mv -v DATA/Par_file_$NAME_IN DATA/Par_file_$NAME_COPY
	
	ersetzt_in DATA/Par_file_$NAME_COPY $NAME_IN $NAME_COPY

	ersetzt_in DATA/Par_file_$NAME_COPY $BASEDIR_IN $BASEDIR_COPY

	vi -e -s -c "/^MODEL/s/= .*/= $MODEL/" -c 'x' DATA/Par_file_$NAME_COPY

	cp -v DATA/Par_file_$NAME_COPY DATA/Par_file

	cd $SEM_HOME/RUNS/
	
        ln -s $cdir .
	
	cd $cur_dir

fi


