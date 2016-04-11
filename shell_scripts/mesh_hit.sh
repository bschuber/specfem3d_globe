#!/bin/sh
#while true; do if test ! -e test.txt ; then break; else echo "nein"; fi; sleep 1; done; echo "fertig"
#while true; do if mpiexec -p IAPAR -N 3 -n 24 ./xspecfem3D; then break; else echo "nochmal probieren..."; fi; sleep 1; done; echo "fertig"
if [ "$1" = "m" ]
then
node=1 
proc=6
else if [ "$1" = "k" ]
then
node=3 
proc=24
fi
fi
mpiexec -p IAPAR -N $node -n $proc ./xmeshfem3D
while test $? -eq 3 ; do echo "Probiere es nochmal..."; mpiexec -p IAPAR -N $node -n $proc ./xmeshfem3D; done; echo "fertig"
