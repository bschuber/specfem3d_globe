#!/bin/bash

cur_dir=`pwd`

for sd in $@
do

  cd $sd

  echo $sd

  stat=0
  for cmp in MXT MXZ MXR
  do

    overwrite_default=n

    if test -s $cmp.tar
    then

      wdir=`pwd -P`
      echo "File $cmp.tar exists in `basename $wdir`"
      read -p "Do you want to overwrite it? y/[n] " overwrite
      case $overwrite in '') overwrite=$overwrite_default; esac

    else

      overwrite=y

    fi
    if [ $overwrite == y ]
    then
      #tar -c -f $cmp.tar `find . -name "*$cmp.sem.sac"`
      tar --transform="s/\.\/proc_[0-9]*\///" -c -f $cmp.tar `find . -name "*$cmp.sem.sac"`
      if [ $? -ne 0 ] 
      then
        stat=$(($stat+1))
      fi
    fi
  done

  if [ $stat -eq 0 ]
  then
    
    rm -Rf proc_*

  fi

#  for i in proc_*
#  do
#  
#    if test -d $i
#    then
#      rmdir $i
#    fi
#
#  done

  cd -

done

