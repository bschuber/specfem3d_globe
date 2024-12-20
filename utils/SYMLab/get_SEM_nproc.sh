#!/bin/bash

#echo 'NPROC=`awk '"'/^NCHUNKS/ || /^NPROC/ {print \$3}'"' DATA/Par_file |' 	>> $JOBFILE
#echo -e '\tawk '"'BEGIN {tmp=1}; {tmp=tmp*\$1}; END {print tmp}'"'`'			>> $JOBFILE

NPROC=`awk '/^NCHUNKS/ || /^NPROC/ {print $3}' DATA/Par_file |
	awk 'BEGIN {tmp=1}; {tmp=tmp*$1}; END {print tmp}'`
	
echo $NPROC

