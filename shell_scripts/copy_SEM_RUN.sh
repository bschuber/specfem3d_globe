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


mkdir $COPYDIR

#cp -RLv $SEM_HOME/RUNS/RUN_TEMPLATE $COPYDIR
#rsync -rcptuLv --exclude=\.svn --exclude=DATA --exclude=INPUT_FILES $SEM_HOME/RUNS/RUN_TEMPLATE/* $COPYDIR

rsync -rcptuLv --exclude=\.svn --exclude=DATA --exclude=INPUT_FILES --exclude=OUTPUT_FILES $INDIR/* $COPYDIR

rm -Rf $COPYDIR/INPUT_FILES

for i in $INDIR/INPUT_FILES  $INDIR/job_SEM_*
do

	cp -Rv $i $COPYDIR/

done

cur_dir=`pwd`

if [ $? -eq 0 ]
then
	cd $COPYDIR

	ln -s $SEM_HOME/DATA .
	mkdir OUTPUT_FILES
	rm -f log-files/*

	cdir=`pwd`

	for i in job_SEM_*
	do
		ersetzt_in $i $NAME_IN $NAME_COPY

		ersetzt_in $i $BASEDIR_IN $BASEDIR_COPY

		ersetzt_in $i $QSUB_NAME_IN $QSUB_NAME_COPY

	done

	mv -v INPUT_FILES/Par_file_$NAME_IN INPUT_FILES/Par_file_$NAME_COPY
	
	ersetzt_in INPUT_FILES/Par_file_$NAME_COPY $NAME_IN $NAME_COPY

	ersetzt_in INPUT_FILES/Par_file_$NAME_COPY $BASEDIR_IN $BASEDIR_COPY

	vi -e -s -c "/^MODEL/s/= .*/= $MODEL/" -c 'x' INPUT_FILES/Par_file_$NAME_COPY

	cp -v INPUT_FILES/Par_file_$NAME_COPY INPUT_FILES/Par_file

	cd $SEM_HOME/RUNS/
	
        ln -s $cdir .
	
	cd $cur_dir

fi


