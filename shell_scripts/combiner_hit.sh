#!/bin/sh
#while true; do if test ! -e test.txt ; then break; else echo "nein"; fi; sleep 1; done; echo "fertig"
#while true; do if mpiexec -p IAPAR -N 3 -n 24 ./xspecfem3D; then break; else echo "nochmal probieren..."; fi; sleep 1; done; echo "fertig"
./go_combiner < combiner_specs.txt
while test $? -eq 3 ; do echo "Probiere es nochmal..."; ./go_combiner < combiner_specs.txt ; done; echo "fertig"
