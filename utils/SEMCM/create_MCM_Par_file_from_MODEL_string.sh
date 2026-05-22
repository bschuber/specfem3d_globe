#!/bin/bash

MCM_Par_file=$STD_IDIR/'MCM.in'

MCM_MODEL=$1

tmp=`echo $MCM_MODEL | sed 's/_/ /g'`

MODEL3D=`echo $tmp | awk '{print $1}'`
MP_TYPE=`echo $tmp | awk '{print $2}'`
MP_COMPOSITION=`echo $tmp | awk '{print $3}'`
MP_ANELASTIC_CORR=`echo $tmp | awk '{print $4}'`
MP_MODEL=${MP_TYPE}_${MP_COMPOSITION}_${MP_ANELASTIC_CORR}
CRUST=`echo $tmp | awk '{print $5}'`
MCM=`echo $tmp | awk '{print $6}'`

MODEL1D='MCM1D00'
CRUST1D='C1D2L'

TAUP_MODEL=$TAUP_MODEL_PATH/'MCM_'$MP_MODEL'_'$CRUST1D'_'$MCM'.npz'
EARTH_FLATTENING=$TAUP_MCM_EARTH_FLATTENING

echo '#!/bin/bash'                                                             >  $MCM_Par_file #ATTENTION: We delete any previous $MCM_Par_file
echo ""                                                                        >> $MCM_Par_file
echo "# MCM "                                                                  >> $MCM_Par_file
echo "MODEL3D=$MODEL3D"                                                        >> $MCM_Par_file
echo "MP_TYPE=$MP_TYPE"                                                        >> $MCM_Par_file
echo "MP_COMPOSITION=$MP_COMPOSITION"                                          >> $MCM_Par_file
echo "MP_ANELASTIC_CORR=$MP_ANELASTIC_CORR"                                    >> $MCM_Par_file
echo "CRUST=$CRUST"                                                            >> $MCM_Par_file
echo "MCM=$MCM"                                                                >> $MCM_Par_file
echo ""                                                                        >> $MCM_Par_file
echo "MP_MODEL=\$MP_TYPE'_'\$MP_COMPOSITION'_'\$MP_ANELASTIC_CORR"             >> $MCM_Par_file
echo "MCM_MODEL=\$MODEL3D'_'\$MP_MODEL'_'\$CRUST1D'_'\$MCM"                    >> $MCM_Par_file
echo ""                                                                        >> $MCM_Par_file
echo "MODEL1D=$MODEL1D"                                                        >> $MCM_Par_file
echo "CRUST1D=$CRUST1D"                                                        >> $MCM_Par_file
echo ""                                                                        >> $MCM_Par_file
echo "TAUP_MODEL=\$TAUP_MODEL_PATH/'MCM_'\$MP_MODEL'_'\$CRUST1D'_'\$MCM'.npz'" >> $MCM_Par_file
echo "EARTH_FLATTENING=$EARTH_FLATTENING"                                      >> $MCM_Par_file
echo "R_EARTH_KM=$R_EARTH_KM"                                                  >> $MCM_Par_file # R_EARTH_KM is defined in $SEMCM_HOME/SETUP/bash_profile
echo ""                                                                        >> $MCM_Par_file
