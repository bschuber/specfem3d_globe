#!/bin/bash

read -p ' Please specify first processor ' proc1

read -p ' Please specify last processor ' proc2

read -p ' Please specify number of time steps ' nt

read -p ' Please specify file type (div,epsdev)  ' f_type

read -p ' Please specify if low or high resolution [0,1] 1=high ' res

read -p ' Please specify region [0,1,2,3]. 0 means all (1-3)  ' region

read -p ' Please specify if wavefield should be normalized [y/n]  ' norm

NTSTEP_BETWEEN_FRAMES=(`grep NTSTEP_BETWEEN_FRAMES INPUT_FILES/Par_file`)
NTBF=${NTSTEP_BETWEEN_FRAMES[2]}

case $region in 
	0) nrb=1; nre=3; cm=0; oc=0; ic=0;;
	1) nrb=1; nre=1; cm=0; oc=1; ic=1;;
	2) nrb=2; nre=2; cm=1; oc=0; ic=1;;
	3) nrb=3; nre=3; cm=1; oc=1; ic=0;;
esac

if [ $norm == 'y' ]
then
if test -f node_all.list; then rm node_all.list; fi
for (( j=$proc1; j<=$proc2; j++ ))
do
echo $j >> node_all.list
done
ersetzt_in src/my_combine_paraview_data.f90 'normalization=.false.' 'normalization=.true.'
make my_combine_paraview_data
echo ' Done make !'
elif [ $norm == 'n' ]
then
ersetzt_in src/my_combine_paraview_data.f90 'normalization=.true.' 'normalization=.false.'
make my_combine_paraview_data
echo ' Done make !'
fi


for (( i=1; i<=nt; i++ ))
do

movie_file='Visualization/movie_'$f_type'_res'$res'_'$i'.pvtu'

echo '<?xml version="1.0"?>' > $movie_file
echo '<VTKFile type="PUnstructuredGrid" version="0.1" byte_order="LittleEndian">' >> $movie_file
echo '  <PUnstructuredGrid GhostLevel="0">' >> $movie_file
echo '    <PPointData Scalars="Scalars_">' >> $movie_file
echo '      <PDataArray type="Float32" Name="Scalars_"/>' >> $movie_file
echo '    </PPointData>' >> $movie_file
echo '    <PPoints>' >> $movie_file
echo '      <PDataArray type="Float32" NumberOfComponents="3"/>' >> $movie_file
echo '    </PPoints>' >> $movie_file

ii=$[ $NTBF * $i ]

it=(`printf "%06i" $ii`)

filename=$f_type'_displ_it'$it

if [ $norm == 'y' ]
then
#./xget_minmax_movie node_all.list $filename RESULTS RESULTS $res $region > /dev/null
cat minmax_movie.dat
fi

for (( j=$proc1; j<=$proc2; j++ ))
do

procn=(`printf "%04i" $j`)

for (( k=$nrb; k<=$nre; k++ ))
do

#if [ $k -eq 1 -a $cm -eq 0 ]
#then 
#    reg_str=crust_mantle
#elif [ $k -eq 2 -a $oc -eq 0 ]
#then 
#    reg_str=outer_core
#elif [ $k -eq 3 -a $ic -eq 0 ]
#then 
#    reg_str=inner_core
#fi

echo $j > node.list

echo ' perfoming ./xmy_combine_paraview_data node.list '$filename' RESULTS RESULTS' $res $k ' now! '

./xmy_combine_paraview_data node.list $filename RESULTS RESULTS $res $k

mesh2vtu 'RESULTS/proc'$procn'_reg'$k'_res'$res'_'$filename'.mesh' 'RESULTS/proc'$procn'_reg'$k'_res'$res'_'$filename'.vtu'

if [ $? -eq 0 ]
then
    rm 'RESULTS/proc'$procn'_reg'$k'_res'$res'_'$filename'.mesh'
fi

echo '    <Piece Source="../RESULTS/proc'$procn'_reg'$k'_res'$res'_'$filename'.vtu"/>' >> $movie_file

done

done

echo '  </PUnstructuredGrid>' >> $movie_file
echo '</VTKFile>' >> $movie_file

done

