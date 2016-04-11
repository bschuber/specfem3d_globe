#!/bin/sh

search=y
database=y
finished=1

CMT_dir=$SEM_HOME/DATA_SEMCM/CMT_DATABASE/

echo ''
echo '            *** GET CMTSOLUTION ***       '

case $1 in -n) search=y database=n;esac

case $1 in -d) search=n database=y;esac

NCMT=$2


# first check CMT Database if CMTSOLUTION is already available

if [ $database == y ]
then

adirs=`find $CMT_dir  -maxdepth 1 -type d | grep -v '\.svn' | sed -s 's!/$!/.!'`;

echo ''
echo '   Following sub-directories are available in local database:'
echo ''

counter=0;
#while [ $counter -lt ${#adirs[@]} ]
#do
for i in ${adirs[@]}
do
#if test -d ${adirs[ $counter ]}
#then

	SUB_DIR[$counter]=`basename $i`

	echo ''
	echo '		'$counter ${SUB_DIR[$counter]}
	echo ''

#fi
counter=$[$counter+1];
done

echo ''
read -p '   Choose one of the directories by corresponding number (0 for the main directory CMT_DATABASE)! ' SB_NR

CMT_dir=$CMT_dir/${SUB_DIR[$SB_NR]}/


#afiles=(`ls ../DATA/CMT_DATABASE`);
afiles=(`ls $CMT_dir/CMTSOLUTION*`);

if [ ${#afiles[@]} -lt 1 ];
then
echo ''
echo '	 NO CMTSOLUTION files available in local database!';
else
echo ''
echo '   Following CMTSOLUTION files are available in local database:'

counter=0;
while [ $counter -lt ${#afiles[@]} ]
do
if test -f $CMT_dir`basename ${afiles[ $counter ]}`
then

header=(`head -1 $CMT_dir$(basename ${afiles[ $counter ]})`)

echo ''
echo '		'$counter `basename ${afiles[ $counter ]}`
echo '                  '${header[@]}
echo ''

fi
counter=$[$counter+1];
done

copy=y
cp_all=n

echo ''
read -p '   Choose one of the files by corresponding number, "a" to choose all, otherwise hit return! ' CMT_NR
case $CMT_NR in 
      '') copy=n;;

      'a') copy=n; cp_all=y;;
esac


af_counter=0

if [ $cp_all == y ]
then
	for af in ${afiles[@]}
	do
		cp $CMT_dir`basename ${af}` INPUT_FILES/

		counter=$[$counter+1];

		#if [ $NCMT -eq 1 ] && [ $af_counter -eq 1 ]
		#then
		#	cp INPUT_FILES/`basename ${afiles[ $CMT_NR ]}` INPUT_FILES/CMTSOLUTION
		#fi


		echo ''
		echo ' *** Copied '${af}' to INPUT_FILES/ *** '

	done

	search=n

fi


if [ $copy == y ]
then
cp $CMT_dir`basename ${afiles[ $CMT_NR ]}` INPUT_FILES

#if [ $NCMT -eq 1 ]
#then
#	cp INPUT_FILES/`basename ${afiles[ $CMT_NR ]}` INPUT_FILES/CMTSOLUTION
#fi

echo ''
echo ' *** Copied '${afiles[ $CMT_NR ]}' to INPUT_FILES/CMTSOLUTION *** '

search=n

fi

fi # afiles lt 1

fi # database


if [ $search == y ]
then

while [ $finished -ne 0 ]
#while [ $? -ne 0 ]
do

# defaults

itype=ymd
yr=1976
mo=1
day=1
oyr=1976
omo=1
oday=1
nd=1
otype=nd
lmw=0
umw=10
llat=-90
ulat=90
llon=-180
ulon=180
lhd=0
uhd=1000

echo ''
echo '   *** Getting new CMTSOLUTION file from the Harvard CMT Catalog! *** '

echo ''
echo ' Give time interval, moment interval and a region(if needed)'
echo ' for searching the Harvard Catalog! '

echo ''
  read -p ' Starting date year?                         [1976] ' yr
   case $yr in '') yr=1976; esac
  read -p ' Starting date month?                           [1] ' mo
   case $mo in '') mo=1;esac
  read -p ' Starting date day?                             [1] ' day
   case $day in '') day=1;esac
  read -p ' Specify number of days (n) or ending date (e)? [n] ' flag
   case $flag in '') flag=n;esac
 case $flag in n) 
  read -p ' Number of days for search interval?            [1] ' nd
   case $nd in '') nd=1;esac
  otype=nd
  ;;
 esac
 case $flag in e)
  otype=ymd
  read -p ' Ending date year?                           [1976] ' oyr
   case $oyr in '') oyr=1976;esac
  read -p ' Ending date month?                             [1] ' omo
   case $omo in '') omo=1;esac
  read -p ' Ending date day?                               [1] ' oday
   case $oday in '') oday=1;esac
  ;;
 esac

  read -p ' Moment magnitude lower bound?                  [0] ' lmw
   case $lmw in '') lmw=0; esac
  read -p ' Moment magnitude upper bound?                 [10] ' umw
   case $umw in '') umw=10; esac

  read -p ' Do you want to specify a certain region?       [n] ' flag
  case $flag in y)
  read -p ' Latitude lower bound?                        [-90] ' llat
   case $llat in '') llat=-90; esac
  read -p ' Latitude upper bound?                         [90] ' ulat
   case $ulat in '') ulat=-90; esac
  read -p ' Longitude lower bound?                      [-180] ' llon
   case $llon in '') llon=-180; esac
  read -p ' Longitude upper bound?                       [180] ' ulon
   case $ulon in '') ulon=180; esac
  read -p ' Source depth lower bound?                      [0] ' lhd
   case $lhd in '') lhd=0; esac
  read -p ' Source depth upper bound?                   [1000] ' uhd
   case $uhd in '') uhd=1000; esac
   ;;
  esac



#url='''http://www.seismology.harvard.edu/cgi-bin/CMT2/form?itype=ymd&yr='$yr'&mo='$mo'&day='$day'&otype='$otype'&oyr='$oyr'&omo='$omo'&oday='$oday'&jyr=1976&jday=1&ojyr=1976&ojday=1&nday='$nd'&lmw='$lmw'&umw='$umw'&lms=0&ums=10&lmb=0&umb=10&llat='$llat'&ulat='$ulat'&llon='$llon'&ulon='$ulon'&lhd='$lhd'&uhd='$uhd'&lts=-9999&uts=9999&lpe1=0&upe1=90&lpe2=0&upe2=90&list=4'''

if [ $SEM_MACHINE == SUPERMUC ]
then
url='''http://localhost:10444/cgi-bin/globalcmt-cgi-bin/CMT4/form?itype=ymd&yr='$yr'&mo='$mo'&day='$day'&otype='$otype'&oyr='$oyr'&omo='$omo'&oday='$oday'&jyr=1976&jday=1&ojyr=1976&ojday=1&nday='$nd'&lmw='$lmw'&umw='$umw'&lms=0&ums=10&lmb=0&umb=10&llat='$llat'&ulat='$ulat'&llon='$llon'&ulon='$ulon'&lhd='$lhd'&uhd='$uhd'&lts=-9999&uts=9999&lpe1=0&upe1=90&lpe2=0&upe2=90&list=4'''
else
url='''http://www.globalcmt.org/cgi-bin/globalcmt-cgi-bin/CMT4/form?itype=ymd&yr='$yr'&mo='$mo'&day='$day'&otype='$otype'&oyr='$oyr'&omo='$omo'&oday='$oday'&jyr=1976&jday=1&ojyr=1976&ojday=1&nday='$nd'&lmw='$lmw'&umw='$umw'&lms=0&ums=10&lmb=0&umb=10&llat='$llat'&ulat='$ulat'&llon='$llon'&ulon='$ulon'&lhd='$lhd'&uhd='$uhd'&lts=-9999&uts=9999&lpe1=0&upe1=90&lpe2=0&upe2=90&list=4'''
fi

echo $url

wget -q -O CMTsearch.out $url

$SEM_HOME/shell_scripts/extract_CMTSOLUTION.sh CMTsearch.out

if [ $? -eq 0 ]
then
finished=0
else
finished=1
fi

done

flag=n

echo ''
  read -p ' Do you want to use the original half duration of CMT? [n] ' flag
        case $flag in '') flag=n; esac

if [ $flag != y ]
then

mv INPUT_FILES/CMTSOLUTION tmp.txt

sed -n 1,3p tmp.txt > INPUT_FILES/CMTSOLUTION
echo 'half duration:   0.0' >> INPUT_FILES/CMTSOLUTION
sed -n 5,13p tmp.txt >> INPUT_FILES/CMTSOLUTION

rm tmp.txt

echo ''
echo ' *** A half duration of 0.0 seconds is used --> Delta Peak! *** '

else
tmp=(`grep 'half duration' INPUT_FILES/CMTSOLUTION`)

echo ''
echo ' *** A half duration of '${tmp[2]}' seconds is used! *** '

fi


echo ''

fi





