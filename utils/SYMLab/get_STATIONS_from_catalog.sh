#!/bin/bash

dir="$1"
catalog="$2"

if [ ! -f "$catalog" ]; then echo 'Catalog not found, script used wrongly, exit'; exit; fi

search=y
database=y
finished=-1

STATIONS_dir=$SEM3D_HOME/DATA/STATIONS_DATABASE/

echo ''
echo '            *** GET STATIONS FROM CATALOG ***       '

#case $1 in -n) search=y database=n;esac

#case $1 in -d) search=n database=y;esac


stat_file=$( grep "STATION_SRC" "$catalog" | awk '{print $3}' | tr -d "\'\"" )
if [ -z "$stat_file" ] || [ ! -f "$stat_file" ]
then
    echo "  *** No station information found in ${catalog}  "
    echo ''
    TEXT=" Do you want to add a station file to catalog ${catalog} ?  "
    set_stat_file=$( ask_user_LOGICAL "$TEXT" true )
else
    set_stat_file=false
fi


if [ -z "$stat_file" ] || [ ! -f "$stat_file" ] 
then


### check STATIONS Database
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

        echo ''
        echo '		'$counter ${afiles[ $counter ]}
        #echo '                  '${header[@]}

    fi
    counter=$[$counter+1];
    done


    STATIONS_NR=$( ask_user_NUM-CHAR " Choose one of the files by corresponding number, otherwise hit return! ") 
    case $STATIONS_NR in '') copy=n; esac


fi # afiles lt 1

stat_file="$STATIONS_dir${afiles[ $STATIONS_NR ]}"
fi

copy=y
if [ x$copy == xy ]
then
    cp "${stat_file}" DATA
    cp DATA/$( basename ${stat_file}) DATA/STATIONS

    echo ''
    echo " *** Copied ${stat_file} to DATA *** "

fi

# write station file to catalog
if [ "$set_stat_file" = "true" ]
then
    sed -i "s|STATION_SRC = .*$|STATION_SRC = \"$stat_file\"|" "$catalog" 
fi

echo ''
