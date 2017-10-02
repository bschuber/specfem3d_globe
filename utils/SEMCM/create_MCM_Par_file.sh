#!/bin/bash

source $SEMCM_SETUP/bash_calculator

# Check for arguments
called_from_script=${1:-false}

# Prepare the input directory
mkdir -p $STD_IDIR

MCM_Par_file=$STD_IDIR/'MCM.in'

#############################################################################
## Default namings (TLC="two-letter-code")

source $SEMCM_UTILS/MCM_default_names.sh

#############################################################################
## Define defaults

MP_AC_SET=false # set false at the beginning explicitely

# Get global defaults first
source $SEMCM_UTILS/MCM.in.default

# Then check whether a local parameter file already exists and get its values
if test -s $MCM_Par_file
then

    source $MCM_Par_file

    # MCM
    MCM_NAME_df=${MCM_NAME:-$MCM_NAME_df}
    MCM_3D_df=${MCM_3D:-$MCM_3D_df}
    
    MCM3D_SH_df=${MCM3D_SH:-$MCM3D_SH_df}
    MCM3D_SH_lmax_df=${MCM3D_SH_lmax:-$MCM3D_SH_lmax_df}
    
    MCM3D_TO_df=${MCM3D_TO:-$MCM3D_TO_df}
    MCM3D_TO_NAME_df=${MCM3D_TO_NAME:-$MCM3D_TO_NAME_df}
    
    MCM3D_LM_df=${MCM3D_LM:-$MCM3D_LM_df}
    MCM3D_oP_df=${MCM3D_oP:-$MCM3D_oP_df}
    MCM3D_oS_df=${MCM3D_oS:-$MCM3D_oS_df}
    
    THERMO_CHEMICAL_df=${THERMO_CHEMICAL:-$THERMO_CHEMICAL_df}

    # Attenuation
    MCM_ATTENUATION_df=${MCM_ATTENUATION:-$MCM_ATTENUATION_df}
    MCM3D_V1_df=${MCM3D_V1:-$MCM3D_V1_df}
    MCM3D_1A_df=${MCM3D_1A:-$MCM3D_1A_df}

    # Mineralogical model
    MP_TYPE_df=${MP_TYPE:-$MP_TYPE_df}
    MP_COMPOSITION_df=${MP_COMPOSITION:-$MP_COMPOSITION_df}
    MP_COMPOSITION2_df=${MP_COMPOSITION2:-$MP_COMPOSITION2_df}

    # Anelastic correction
    MP_ANELASTIC_CORR_df=${MP_ANELASTIC_CORR:-$MP_ANELASTIC_CORR_df}
    MP_AC_Q_df=${MP_AC_Q:-$MP_AC_Q_df}
    MP_AC_a_df=${MP_AC_a:-$MP_AC_a_df}
    MP_AC_E_df=${MP_AC_E:-$MP_AC_E_df}
    
    # Crust
    USE_CRUST3D_df=${USE_CRUST3D:-$USE_CRUST3D_df}
    USE_CRUST1D_ONELAYER_df=${USE_CRUST1D_ONELAYER:-$USE_CRUST1D_ONELAYER_df}
    USE_CRUST1D_PREM_df=${USE_CRUST1D_PREM:-$USE_CRUST1D_PREM_df}

fi

# End of default definition
#############################################################################


#############################################################################
# Get input from command line

echo ' '
if ! $called_from_script
then
    echo '*********************************************************************************'
    echo '*********************************************************************************'
fi
echo ' '
echo '                       *** SETUP-SCRIPT for MCM parameters ***                   '
echo ' '
if ! $called_from_script
then
    echo '                      (default values are given in brackets [])                  '
    echo ' '
    echo '*********************************************************************************'
fi

# Start with information on the mantle convection model and how it should be represented (e.g., shperical harmonics or not)
echo ' '
read -p " Please specify the name of the MCM              (e.g. S09-M2, N16-EB16) [$MCM_NAME_df] " input
MCM_NAME=${input:-$MCM_NAME_df}

if test -s $STD_MCM_DIR/$MCM_NAME/$MCM_NAME'.in'
then
    source $STD_MCM_DIR/$MCM_NAME/$MCM_NAME'.in'
else
    echo " Input file $STD_MCM_DIR/$MCM_NAME/$MCM_NAME.in is missing! "
    echo " Please provide the file and run this script again. Exiting... "
    exit
fi

if $MCM_3D_df && ! $MCM3D_SH_df && ! $MCM3D_TO_df && ! $MCM3D_LM_df && ! $MCM3D_oP_df && ! $MCM3D_oS_df
then
    standard_3D_df=true
    echo ' '
    read -p " Do you want to run a standard 3-D MCM    (whole-mantle 3-D vs, vp, rho: y/n) [`truefalse_2_yesno $standard_3D_df | colrm 2`] " yesno
    standard_3D=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $standard_3D_df)}`
else
    standard_3D=false
fi

if ! $standard_3D
then

    tmp=`switch_truefalse $MCM_3D_df`
    echo ' '
    read -p " Do you want to use 1-D velocities (vs,vp,rho) in the mantle?           (y/n) [`truefalse_2_yesno $tmp | colrm 2`] " yesno
    #case $yesno in '') yesno=`truefalse_2_yesno $(switch_truefalse $MCM_3D_df)`; esac
    #MCM_3D=`switch_truefalse $(yesno_2_truefalse $yesno)`
    tmp2=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $tmp)}`
    MCM_3D=`switch_truefalse $tmp2`

    if $MCM_3D
    then

        echo ' '
        read -p " Do you want to use a spherical harmonics expansion of the MCM?         (y/n) [`truefalse_2_yesno $MCM3D_SH_df | colrm 2`] " yesno
        MCM3D_SH=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_SH_df)}`
    
        if $MCM3D_SH
        then
            echo ' '
            read -p " Please specify the maximum SH degree                                        [$MCM3D_SH_lmax_df] " input
            MCM3D_SH_lmax=${input:-$MCM3D_SH_lmax_df}
            MCM3D_TO=false # explicitely

        else

            echo ' '
            read -p " Do you want to use a tomographic version of the MCM?                   (y/n) [`truefalse_2_yesno $MCM3D_TO_df | colrm 2`] " yesno
            MCM3D_TO=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_TO_df)}`
    
            if $MCM3D_TO
            then
                echo ' '
                read -p " Please specify the name of the tomographic representation               [$MCM3D_TO_NAME_df] " input
                #read -p " Please specify the the maximum degree of the TF operator used           [$MCM3D_TO_lmax_df] " input
                MCM3D_TO_NAME=${input:-$MCM3D_TO_NAME_df}
                #MODEL3D_VC=$MODEL3D_VC'-'$TLC_TOMO
            fi
    
        fi
    
        echo ' '
        read -p " Do you want to run a lower-mantle version of the MCM?                  (y/n) [`truefalse_2_yesno $MCM3D_LM_df | colrm 2`] " yesno
        MCM3D_LM=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_LM_df)}`

        echo ' '
        read -p " Do you want to use 3-D heterogeneity only for vp?                      (y/n) [`truefalse_2_yesno $MCM3D_oP_df | colrm 2`] " yesno
        MCM3D_oP=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_oP_df)}`

        if $MCM3D_oP
        then
            MCM3D_oS=false # explicitely
        else
            echo ' '
            read -p " Do you want to use 3-D heterogeneity only for vs?                      (y/n) [`truefalse_2_yesno $MCM3D_oS_df | colrm 2`] " yesno
            MCM3D_oS=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_oS_df)}`
        fi

    fi

fi

# Check for attenuation
echo ' '
read -p " Do you want to use attenuation in the SEM3D simulations?               (y/n) [`truefalse_2_yesno $MCM_ATTENUATION_df | colrm 2`] " yesno
MCM_ATTENUATION=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM_ATTENUATION_df)}`


if $MCM_ATTENUATION
then

    MP_ANELASTIC_CORR=true # we always do the anelastic correction in case of 3-D attenuation to be self-consistent
    MP_AC_SET=true
    echo ' '
    echo "     NOTE: When attenuation is used, we will use an anelastic correction (AC) by default!"
    echo "           (change this in $MCM_Par_file later if necessary)!"

    if $MCM_3D
    then

        echo ' '
        read -p " Do you want to use 3-D velocities together with 1-D Q?                 (y/n) [`truefalse_2_yesno $MCM3D_1A_df | colrm 2`] " yesno
        MCM3D_1A=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_1A_df)}`

        #if ! $MCM3D_1A
        #then
        #fi

    else

        echo ' '
        read -p " Do you want to use 1-D velocities in the mantle together with 3-D Q?   (y/n) [`truefalse_2_yesno $MCM3D_V1_df | colrm 2`] " yesno
        MCM3D_V1=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MCM3D_V1_df)}`
            
        if $MCM3D_V1
        then
            MCM_3D=true
        fi
    fi

fi


# Now check for details on the mineralogical setup
echo ' '
read -p " Is the MCM in use a thermo-chemical model?                             (y/n) [`truefalse_2_yesno $THERMO_CHEMICAL_df | colrm 2`] " yesno
THERMO_CHEMICAL=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $THERMO_CHEMICAL_df)}`
                
# Now ask for information on the mineralogical model to be used

echo ' '
read -p " Please specify the mineralogical model to use                     [$MP_TYPE_df] " input
MP_TYPE=${input:-$MP_TYPE_df}
##MP_TYPE=$MP_PREFIX`echo $MP_TYPE |  sed 's/\([a-zA-Z]\).*\([0-9][0-9]\)/\1\2/'`

if $THERMO_CHEMICAL
then

    ##MP_CC='XTC'
    echo ' '
    read -p " Please specify the chemical composition of 'normal' mantle            [$MP_COMPOSITION_df] " input
    MP_COMPOSITION=${input:-$MP_COMPOSITION_df}

    read -p " Please specify the chemical composition of 'dense' component            [$MP_COMPOSITION2_df] " input
    MP_COMPOSITION2=${input:-$MP_COMPOSITION2_df}

    ##MP_CC=$MP_CC'-'`lc2uc ${MP_COMPOSITION:0:2}`'+'`lc2uc ${MP_COMPOSITION2:0:2}`

else

    ##MP_CC='X'
    echo ' '
    read -p " Please specify the chemical composition to use        (e.g., basalt)  [$MP_COMPOSITION_df] " input
    MP_COMPOSITION=${input:-$MP_COMPOSITION_df}

    ##MP_CC=$MP_CC`lc2uc ${MP_COMPOSITION:0:2}`

fi

if ! $MP_AC_SET
then
    echo ' '
    read -p " Do you want to use an anelastic correction (AC) for the MP velocities? (y/n) [`truefalse_2_yesno $MP_ANELASTIC_CORR_df | colrm 2`] " yesno
    MP_ANELASTIC_CORR=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $MP_ANELASTIC_CORR_df)}`
fi
                
if $MP_ANELASTIC_CORR
then

    echo ' '
    read -p " Please specify the 1-D Q profile to use as reference                      [$MP_AC_Q_df] " input
    MP_AC_Q=${input:-$MP_AC_Q_df}

    echo ' '
    read -p " Please specify the factor of frequency dependence of Q (alpha)            [$MP_AC_a_df] " input
    MP_AC_a=${input:-$MP_AC_a_df}

    echo ' '
    read -p " Please specify the the activation energy E*                                [$MP_AC_E_df] " input
    MP_AC_E=${input:-$MP_AC_E_df}


    ##MP_ACC='Q'`lc2uc $MP_AC_Q`'-alpha'`shcalc "$MP_AC_a*100" | awk '{printf "%03i", $1}'`'-E'`echo $MP_AC_E | awk '{printf "%03i", $1}'`

fi

##MP_MODEL=${MP_TYPE}_${MP_CC}_${MP_ACC}


# Now get info on crustal structure
echo ' '
read -p " Do you want to use a 3-D crust on top of the MCM                       (y/n) [`truefalse_2_yesno $USE_CRUST3D_df | colrm 2`] " yesno
USE_CRUST3D=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $USE_CRUST3D_df)}`
                
if ! $USE_CRUST3D
then

    echo ' '
    read -p " Do you want to use a one-layer 1-D crust                               (y/n) [`truefalse_2_yesno $USE_CRUST1D_ONELAYER_df | colrm 2`] " yesno
    USE_CRUST1D_ONELAYER=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $USE_CRUST1D_ONELAYER_df)}`
                
    echo ' '
    read -p " Do you want to use the exact PREM 1-D crust                            (y/n) [`truefalse_2_yesno $USE_CRUST1D_PREM_df | colrm 2`] " yesno
    USE_CRUST1D_PREM=`yesno_2_truefalse ${yesno:-$(truefalse_2_yesno $USE_CRUST1D_PREM_df)}`
                
fi

EARTH_FLATTENING=$TAUP_MCM_EARTH_FLATTENING

echo ' '
# End input from command line
#############################################################################




#############################################################################
# Now genereate the new MCM parameter file

echo '#!/bin/bash'                                                                          >  $MCM_Par_file #ATTENTION: We delete any previous $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo '# General input parameters from the mantle convection model'                          >> $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo '#--------------------------------------------------------------------------------'    >> $MCM_Par_file
echo '#--------------------------------------------------------------------------------'    >> $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "# MCM "                                                                               >> $MCM_Par_file
echo "MCM_NAME='$MCM_NAME'"                                                                 >> $MCM_Par_file
echo "cname='$cname'"                                                                       >> $MCM_Par_file
echo "idump=$idump"                                                                         >> $MCM_Par_file
echo "mt_MCM=$mt"                                                                           >> $MCM_Par_file
echo "nt_MCM=$nt"                                                                           >> $MCM_Par_file
echo "nd_MCM=$nd"                                                                           >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "MCM_3D=${MCM_3D:-$MCM_3D_df}"                                                         >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "MCM3D_SH=${MCM3D_SH:-$MCM3D_SH_df}"                                                   >> $MCM_Par_file
echo "MCM3D_SH_lmax=${MCM3D_SH_lmax:-$MCM3D_SH_lmax_df}"                                    >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "MCM3D_TO=${MCM3D_TO:-$MCM3D_TO_df}"                                                   >> $MCM_Par_file
echo "MCM3D_TO_NAME='${MCM3D_TO_NAME:-$MCM3D_TO_NAME_df}'"                                  >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "MCM3D_LM=${MCM3D_LM:-$MCM3D_LM_df}"                                                   >> $MCM_Par_file
echo "MCM3D_oP=${MCM3D_oP:-$MCM3D_oP_df}"                                                   >> $MCM_Par_file
echo "MCM3D_oS=${MCM3D_oS:-$MCM3D_oS_df}"                                                   >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo '# If you set THERMO_CHEMICAL to "true", make sure to provide two MP compositions below'>> $MCM_Par_file
echo "THERMO_CHEMICAL=$THERMO_CHEMICAL"                                                     >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "# Attenuation"                                                                        >> $MCM_Par_file
echo "MCM_ATTENUATION=${MCM_ATTENUATION:-$MCM_ATTENUATION_df}"                              >> $MCM_Par_file
echo "MCM3D_V1=${MCM3D_V1:-$MCM3D_V1_df}"                                                   >> $MCM_Par_file
echo "MCM3D_1A=${MCM3D_1A:-$MCM3D_1A_df}"                                                   >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "# Mineralogical model"                                                                >> $MCM_Par_file
echo "MP_TYPE='$MP_TYPE'"                                                                   >> $MCM_Par_file
echo "MP_COMPOSITION='$MP_COMPOSITION'"                                                     >> $MCM_Par_file
echo "MP_COMPOSITION2='$MP_COMPOSITION2'"                                                   >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "# Anelastic correction"                                                               >> $MCM_Par_file
echo "MP_ANELASTIC_CORR=${MP_ANELASTIC_CORR:-$MP_ANELASTIC_CORR_df}"                        >> $MCM_Par_file
echo "MP_AC_Q='${MP_AC_Q:-$MP_AC_Q_df}'"                                                    >> $MCM_Par_file
echo "MP_AC_a=${MP_AC_a:-$MP_AC_a_df}"                                                      >> $MCM_Par_file
echo "MP_AC_E=${MP_AC_E:-$MP_AC_E_df}"                                                      >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "# Crust"                                                                              >> $MCM_Par_file
echo "USE_CRUST3D=$USE_CRUST3D"                                                             >> $MCM_Par_file
echo "USE_CRUST1D_ONELAYER=$USE_CRUST1D_ONELAYER"                                           >> $MCM_Par_file
echo "USE_CRUST1D_PREM=$USE_CRUST1D_PREM"                                                   >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo "# Additional variables"                                                               >> $MCM_Par_file
echo "EARTH_FLATTENING=$EARTH_FLATTENING"                                                   >> $MCM_Par_file
echo "R_EARTH_KM=$R_EARTH_KM"                                                               >> $MCM_Par_file # R_EARTH_KM is defined in $SEMCM_HOME/SETUP/bash_profile
echo ""                                                                                     >> $MCM_Par_file
echo "source \$SEMCM_UTILS/create_MCM_Par_file_derived_variables.sh"                        >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
#echo "MP_MODEL=\$MP_TYPE'_'\$MP_COMPOSITION'_'\$MP_ACC"                                     >> $MCM_Par_file
#echo "MCM_MODEL=\$MODEL3D'_'\$MP_MODEL'_'\$CRUST1D'_'\$MCM_NAME"                            >> $MCM_Par_file
#echo ""                                                                                     >> $MCM_Par_file
#echo "MODEL1D=$MODEL1D"                                                                     >> $MCM_Par_file
#echo "CRUST1D=${CRUST1D:-$CRUST1D_df}"                                                      >> $MCM_Par_file
#echo ""                                                                                     >> $MCM_Par_file
#echo "TAUP_MODEL=\$TAUP_MODEL_PATH/'MCM_'\$MP_MODEL'_'\$CRUST1D'_'\$MCM_NAME'.npz'"         >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo '# End of input'                                                                       >> $MCM_Par_file
echo '#--------------------------------------------------------------------------------'    >> $MCM_Par_file
echo '#--------------------------------------------------------------------------------'    >> $MCM_Par_file
echo '#'                                                                                    >> $MCM_Par_file
echo ""                                                                                     >> $MCM_Par_file


if ! $called_from_script
then
    echo ' '
    echo '*********************************************************************************'
fi
echo ' '
echo '                   *** SETUP-SCRIPT for MCM parameters - Finished! ***               '
echo ' '
if ! $called_from_script
then
    echo '                      (default values are given in brackets [])                  '
    echo ' '
    echo '*********************************************************************************'
    echo '*********************************************************************************'
fi
echo ' '


