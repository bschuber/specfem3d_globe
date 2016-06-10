#!/bin/bash

Pfile_in=$1

Pdefaults_sh=$2


echo '#!/bin/bash' > $Pdefaults_sh

echo '' >> $Pdefaults_sh

grep '=' $Pfile_in | grep -v '^#' | sed 's/[ ]*//g' | sed -e 's/$/\n/' |  sed 's/#.*//' >> $Pdefaults_sh

chmod 744 $Pdefaults_sh

