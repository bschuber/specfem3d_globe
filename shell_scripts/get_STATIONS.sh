#!/bin/sh

search=y
database=y
finished=-1

STATIONS_dir=$SEM_HOME/DATA/STATIONS_DATABASE/

echo ''
echo '            *** GET STATIONS ***       '

#case $1 in -n) search=y database=n;esac

#case $1 in -d) search=n database=y;esac

# check STATIONS Database

#afiles=(`ls ../DATA/STATIONS_DATABASE`);
afiles=(`ls $STATIONS_dir`);

if [ ${#afiles[@]} -lt 1 ];
then
echo ''
echo '	 NO STATIONS files available in local database!';
else
echo ''
echo '   Following STATIONS files are available in local database:'

counter=0;
while [ $counter -lt ${#afiles[@]} ]
do
if test -f $STATIONS_dir${afiles[ $counter ]}
then

#header=(`head -1 $STATIONS_dir${afiles[ $counter ]}`)

echo ''
echo '		'$counter ${afiles[ $counter ]}
#echo '                  '${header[@]}

fi
counter=$[$counter+1];
done

copy=y

echo ''
read -p '   Choose one of the files by corresponding number, otherwise hit return! ' STATIONS_NR
      case $STATIONS_NR in '') copy=n; esac

if [ $copy == y ]
then
cp $STATIONS_dir${afiles[ $STATIONS_NR ]} INPUT_FILES
cp INPUT_FILES/${afiles[ $STATIONS_NR ]} INPUT_FILES/STATIONS

echo ''
echo ' *** Copied '${afiles[ $STATIONS_NR ]}' to INPUT_FILES *** '

fi

fi # afiles lt 1

echo ''
