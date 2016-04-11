#!/bin/bash

function create_SEM_Par_file {

stat=1

type=$2

case $2 in '')
type=-s  # default
;;
esac

name=$1

# defaults!

SIMULATION_TYPE=1
NOISE_TOMOGRAPHY=0

SAVE_FORWARD=.false.

NCHUNKS=6
ANGULAR_WIDTH_XI_IN_DEGREES=90
ANGULAR_WIDTH_ETA_IN_DEGREES=90
CENTER_LATITUDE_IN_DEGREES=0
CENTER_LONGITUDE_IN_DEGREES=0
GAMMA_ROTATION_AZIMUTH=0

NEX=480
NPROC=12
MODEL=MCM3D00_MPS11_XPY_Q_C1D2L_S09-M2

OCEANS=.false.
ELLIPTICITY=.false.
TOPOGRAPHY=.false.
GRAVITY=.false.
ROTATION=.false.
ATTENUATION=.false.

ABSORBING_CONDITIONS=.false.
RECORD_LENGTH_IN_MINUTES=35

MOVIE_SURFACE=.false.
MOVIE_VOLUME=.false.
MOVIE_COARSE=.false.
NTSTEP_BETWEEN_FRAMES=100
HDUR_MOVIE=0

MOVIE_VOLUME_TYPE=2
MOVIE_TOP_KM=-100.0
MOVIE_BOTTOM_KM=1000.0
MOVIE_WEST_DEG=-90.0
MOVIE_EAST_DEG=90.0
MOVIE_NORTH_DEG=90.0
MOVIE_SOUTH_DEG=-90.0
MOVIE_START=0
MOVIE_STOP=40000

SAVE_MESH_FILES=.false.

NUMBER_OF_RUNS=1
NUMBER_OF_THIS_RUN=1

LOCAL_PATH=$SEM_LOCAL_PATH/${name}_LOCAL_PATH/

NTSTEP_BETWEEN_OUTPUT_INFO=500
NTSTEP_BETWEEN_OUTPUT_SEISMOS=5000
NTSTEP_BETWEEN_READ_ADJSRC=1000

OUTPUT_SEISMOS_ASCII_TEXT=.false. 
OUTPUT_SEISMOS_SAC_ALPHANUM=.false.
OUTPUT_SEISMOS_SAC_BINARY=.true.

ROTATE_SEISMOGRAMS_RT=.true.

WRITE_SEISMOGRAMS_BY_MASTER=.false.

SAVE_ALL_SEISMOS_IN_ONE_FILE=.false.
USE_BINARY_FOR_LARGE_FILE=.false.

RECEIVERS_CAN_BE_BURIED=.false.

PRINT_SOURCE_TIME_FUNCTION=.false.

# end defaults

echo ""
echo "            *** CREATE SEM Par_file!  ***         "

#case $2 in
#         -e|--extended) type=e
#         ;;
#esac

if [ $type == -d ]
then

echo ""
echo "*** Using default values ***"

# do nothing -> defaults are taken

elif [ $type == -e ]
then

echo ""
echo "*** Full version ***"
echo ""

  DEFAULT=$SIMULATION_TYPE
  read -p " SIMULATION_TYPE ?                                  [$DEFAULT] " SIMULATION_TYPE
          case $SIMULATION_TYPE in '') SIMULATION_TYPE=$DEFAULT;esac
	  
  DEFAULT=$SAVE_FORWARD
  read -p " SAVE_FORWARD ?                               [$DEFAULT] " SAVE_FORWARD
          case $SAVE_FORWARD in '') SAVE_FORWARD=$DEFAULT ;esac
	  
  DEFAULT=$NCHUNKS
  read -p " Number of chunks?                                  [$DEFAULT] " NCHUNKS
          case $NCHUNKS in '') NCHUNKS=$DEFAULT;esac
       if [ $NCHUNKS -gt 6 ]; then echo "NCHUNKS is not correct! Must be 1,2,3 or 6! " exit; fi
       if [ $NCHUNKS -eq 4 ]; then echo "NCHUNKS is not correct! Must be 1,2,3 or 6! " exit; fi
       if [ $NCHUNKS -eq 5 ]; then echo "NCHUNKS is not correct! Must be 1,2,3 or 6! " exit; fi
       if [ $NCHUNKS -lt 1 ]; then echo "NCHUNKS is not correct! Must be 1,2,3 or 6! " exit; fi

  if [ $NCHUNKS != 6 ]
  then

  DEFAULT=$ANGULAR_WIDTH_XI_IN_DEGREES
  read -p "ANGULAR_WIDTH_XI_IN_DEGREES?                   [$DEFAULT] " ANGULAR_WIDTH_XI_IN_DEGREES
          case $ANGULAR_WIDTH_XI_IN_DEGREES in '') ANGULAR_WIDTH_XI_IN_DEGREES=$DEFAULT;esac

  DEFAULT=$ANGULAR_WIDTH_ETA_IN_DEGREES
  read -p "ANGULAR_WIDTH_ETA_IN_DEGREES?                  [$DEFAULT] " ANGULAR_WIDTH_ETA_IN_DEGREES
          case $ANGULAR_WIDTH_ETA_IN_DEGREES in '') ANGULAR_WIDTH_ETA_IN_DEGREES=$DEFAULT;esac

  DEFAULT=$CENTER_LATITUDE_IN_DEGREES
  read -p "CENTER_LATITUDE_IN_DEGREES?                    [$DEFAULT] " CENTER_LATITUDE_IN_DEGREES
          case $CENTER_LATITUDE_IN_DEGREES in '') CENTER_LATITUDE_IN_DEGREES=$DEFAULT;esac

  DEFAULT=$CENTER_LONGITUDE_IN_DEGREES
  read -p "CENTER_LONGITUDE_IN_DEGREES?                   [$DEFAULT] " CENTER_LONGITUDE_IN_DEGREES 
          case $CENTER_LONGITUDE_IN_DEGREES in '') CENTER_LONGITUDE_IN_DEGREES=$DEFAULT;esac

  DEFAULT=$GAMMA_ROTATION_AZIMUTH
  read -p "GAMMA_ROTATION_AZIMUTH?                        [$DEFAULT] " GAMMA_ROTATION_AZIMUTH
          case $GAMMA_ROTATION_AZIMUTH in '') GAMMA_ROTATION_AZIMUTH=$DEFAULT;esac
  fi
    
  DEFAULT=$NEX
  read -p "Number of elements per chunk (1 direction)?      [$DEFAULT] " NEX
          case $NEX in '') NEX=$DEFAULT;esac
  DEFAULT=$NPROC
  read -p "Number of processors per chunk (1 direction)?      [$DEFAULT] " NPROC
          case $NPROC in '') NPROC=$DEFAULT;esac

  DEFAULT=$MODEL
  read -p "Model to be used for simulations?       [$DEFAULT] " MODEL
          case $MODEL in '') MODEL=$DEFAULT;esac

  if [ $OCEANS == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use ocean loading?                                 [$DEFAULT] " flag
          case $flag in y) OCEANS=.true.; ;; esac
          case $flag in n) OCEANS=.false.; ;; esac
	  
  if [ $ELLIPTICITY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use ellipticity?                                   [$DEFAULT] " flag
          case $flag in y) ELLIPTICITY=.true.; ;; esac
          case $flag in n) ELLIPTICITY=.false.; ;; esac

  if [ $TOPOGRAPHY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use topography/bathymetry?                         [$DEFAULT] " flag
          case $flag in y) TOPOGRAPHY=.true.; ;; esac
          case $flag in n) TOPOGRAPHY=.false.; ;; esac
	  
  if [ $GRAVITY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use self-gravity of Earth?                         [$DEFAULT] " flag
          case $flag in y) GRAVITY=.true.; ;; esac
          case $flag in n) GRAVITY=.false.; ;; esac
	
  if [ $ROTATION == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use rotation of Earth?                             [$DEFAULT] " flag
          case $flag in y) ROTATION=.true.; ;; esac
          case $flag in n) ROTATION=.false.; ;; esac

  if [ $ATTENUATION == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use attenuation?                                   [$DEFAULT] " flag
          case $flag in y) ATTENUATION=.true.; ;; esac
          case $flag in n) ATTENUATION=.false.; ;; esac

  if [ $NCHUNKS != 6 ]
  then
  if [ $ABSORBING_CONDITIONS == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use absorbing boundary conditions?                 [$DEFAULT] " flag
          case $flag in y) ABSORBING_CONDITIONS=.true.; ;; esac
          case $flag in n) ABSORBING_CONDITIONS=.false.; ;; esac
  fi
  
  DEFAULT=$RECORD_LENGTH_IN_MINUTES
  read -p "Give record length of seismograms in minutes ?    [$DEFAULT] " RECORD_LENGTH_IN_MINUTES
          case $RECORD_LENGTH_IN_MINUTES in '') RECORD_LENGTH_IN_MINUTES=$DEFAULT; esac

  flag1=n
  flag2=n

  if [ $MOVIE_SURFACE == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Create surface movie?                              [$DEFAULT] " flag
          case $flag in y) MOVIE_SURFACE=.true.; flag1=y ;; esac
          case $flag in n) MOVIE_SURFACE=.false.; flag1=n ;; esac

  if [ $MOVIE_VOLUME == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Create volume movie?                               [$DEFAULT] " flag
          case $flag in y) MOVIE_VOLUME=.true.; flag2=y;; esac
          case $flag in n) MOVIE_VOLUME=.false.; flag2=n;; esac

	  
  if [ $MOVIE_COARSE == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use MOVIE_COARSE for movie?                        [$DEFAULT] " flag
          case $flag in y) MOVIE_COARSE=.true.; ;; esac
          case $flag in n) MOVIE_COARSE=.false.; ;; esac
	  
  if [ $flag1 == "y" ] || [ $flag2 == "y" ]
  then

    DEFAULT=$NTSTEP_BETWEEN_FRAMES
    read -p "Give NTSTEP_BETWEEN_FRAMES!                    [$DEFAULT] " NTSTEP_BETWEEN_FRAMES
          case $NTSTEP_BETWEEN_FRAMES in '') NTSTEP_BETWEEN_FRAMES=$DEFAULT;esac

    DEFAULT=$HDUR_MOVIE
    read -p "Give Half duration for Movie!                 [$DEFAULT] " HDUR_MOVIE
          case $HDUR_MOVIE in '') HDUR_MOVIE=$DEFAULT;esac


    DEFAULT=$MOVIE_VOLUME_TYPE
    read -p "Give MOVIE_VOLUME_TYPE!                 [$DEFAULT] " MOVIE_VOLUME_TYPE
          case $MOVIE_VOLUME_TYPE in '') MOVIE_VOLUME_TYPE=$DEFAULT;esac

    DEFAULT=$MOVIE_TOP_KM
    read -p "Give MOVIE_TOP_KM!                 [$DEFAULT] " MOVIE_TOP_KM
          case $MOVIE_TOP_KM in '') MOVIE_TOP_KM=$DEFAULT;esac

    DEFAULT=$MOVIE_BOTTOM_KM
    read -p "Give MOVIE_BOTTOM_KM!                 [$DEFAULT] " MOVIE_BOTTOM_KM
          case $MOVIE_BOTTOM_KM in '') MOVIE_BOTTOM_KM=$DEFAULT;esac

    DEFAULT=$MOVIE_WEST_DEG
    read -p "Give MOVIE_WEST_DEG!                 [$DEFAULT] " MOVIE_WEST_DEG
          case $MOVIE_WEST_DEG in '') MOVIE_WEST_DEG=$DEFAULT;esac

    DEFAULT=$MOVIE_EAST_DEG
    read -p "Give MOVIE_EAST_DEG!                 [$DEFAULT] " MOVIE_EAST_DEG
          case $MOVIE_EAST_DEG in '') MOVIE_EAST_DEG=$DEFAULT;esac

    DEFAULT=$MOVIE_NORTH_DEG
    read -p "Give MOVIE_NORTH_DEG!                 [$DEFAULT] " MOVIE_NORTH_DEG
          case $MOVIE_NORTH_DEG in '') MOVIE_NORTH_DEG=$DEFAULT;esac

    DEFAULT=$MOVIE_SOUTH_DEG
    read -p "Give MOVIE_SOUTH_DEG!                 [$DEFAULT] " MOVIE_SOUTH_DEG
          case $MOVIE_SOUTH_DEG in '') MOVIE_SOUTH_DEG=$DEFAULT;esac

    DEFAULT=$MOVIE_START
    read -p "Give MOVIE_START!                 [$DEFAULT] " MOVIE_START
          case $MOVIE_START in '') MOVIE_START=$DEFAULT;esac

    DEFAULT=$MOVIE_STOP
    read -p "Give MOVIE_STOP!                 [$DEFAULT] " MOVIE_STOP
          case $MOVIE_STOP in '') MOVIE_STOP=$DEFAULT;esac

  fi


  if [ $SAVE_MESH_FILES == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Save AVS/DX files for visualization of the model?  [$DEFAULT] " flag
          case $flag in y) SAVE_MESH_FILES=.true.; ;; esac
          case $flag in n) SAVE_MESH_FILES=.false.; ;; esac

  DEFAULT=$NUMBER_OF_RUNS
  read -p "Number of runs?                                    [$DEFAULT] " NUMBER_OF_RUNS
          case $NUMBER_OF_RUNS  in '') NUMBER_OF_RUNS=$DEFAULT;esac

  if [ $NUMBER_OF_RUNS -gt 1 ]
  then
  DEFAULT=$NUMBER_OF_THIS_RUN
  read -p "Number of this run?                                [$DEFAULT] " NUMBER_OF_THIS_RUN
          case $NUMBER_OF_THIS_RUN in '') NUMBER_OF_THIS_RUN=$DEFAULT;esac
  fi

  DEFAULT=$LOCAL_PATH
  read -p " Use LOCAL_PATH=$LOCAL_PATH?                        [y] " flag
          case $flag in
                    n)  read -p "Give LOCAL_PATH!                                       " LOCAL_PATH
                    ;;
          esac

  test -d $LOCAL_PATH
  if [ $? != 0 ]; then mkdir $LOCAL_PATH; fi
  test -d $LOCAL_PATH/seismograms
  if [ $? != 0 ]; then mkdir $LOCAL_PATH/seismograms; fi
   
  DEFAULT=$NTSTEP_BETWEEN_OUTPUT_INFO
  read -p "Give NTSTEP_BETWEEN_OUTPUT_INFO?                 [$DEFAULT] " NTSTEP_BETWEEN_OUTPUT_INFO
          case $NTSTEP_BETWEEN_OUTPUT_INFO in '') NTSTEP_BETWEEN_OUTPUT_INFO=$DEFAULT;esac

  DEFAULT=$NTSTEP_BETWEEN_OUTPUT_SEISMOS
  read -p "Give NTSTEP_BETWEEN_OUTPUT_SEISMOS?             [$DEFAULT] " NTSTEP_BETWEEN_OUTPUT_SEISMOS
          case $NTSTEP_BETWEEN_OUTPUT_SEISMOS in '') NTSTEP_BETWEEN_OUTPUT_SEISMOS=$DEFAULT;esac

  if [ $OUTPUT_SEISMOS_ASCII_TEXT == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use OUTPUT_SEISMOS_ASCII_TEXT?              [$DEFAULT] " flag
          case $flag in y) OUTPUT_SEISMOS_ASCII_TEXT=.true.;esac
          case $flag in n) OUTPUT_SEISMOS_ASCII_TEXT=.false.;esac
 
  if [ $OUTPUT_SEISMOS_SAC_ALPHANUM == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use OUTPUT_SEISMOS_SAC_ALPHANUM?              [$DEFAULT] " flag
          case $flag in y) OUTPUT_SEISMOS_SAC_ALPHANUM=.true.;esac
          case $flag in n) OUTPUT_SEISMOS_SAC_ALPHANUM=.false.;esac
 
  if [ $OUTPUT_SEISMOS_SAC_BINARY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use OUTPUT_SEISMOS_SAC_BINARY?              [$DEFAULT] " flag
          case $flag in y) OUTPUT_SEISMOS_SAC_BINARY=.true.;esac
          case $flag in n) OUTPUT_SEISMOS_SAC_BINARY=.false.;esac
 
  if [ $ROTATE_SEISMOGRAMS_RT == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use ROTATE_SEISMOGRAMS_RT?              [$DEFAULT] " flag
          case $flag in y) ROTATE_SEISMOGRAMS_RT=.true.;esac
          case $flag in n) ROTATE_SEISMOGRAMS_RT=.false.;esac
 
  if [ $WRITE_SEISMOGRAMS_BY_MASTER == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use WRITE_SEISMOGRAMS_BY_MASTER?              [$DEFAULT] " flag
          case $flag in y) WRITE_SEISMOGRAMS_BY_MASTER=.true.;esac
          case $flag in n) WRITE_SEISMOGRAMS_BY_MASTER=.false.;esac
 
  if [ $SAVE_ALL_SEISMOS_IN_ONE_FILE == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use SAVE_ALL_SEISMOS_IN_ONE_FILE?              [$DEFAULT] " flag
          case $flag in y) SAVE_ALL_SEISMOS_IN_ONE_FILE=.true.;esac
          case $flag in n) SAVE_ALL_SEISMOS_IN_ONE_FILE=.false.;esac

  if [ $USE_BINARY_FOR_LARGE_FILE == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use USE_BINARY_FOR_LARGE_FILE?              [$DEFAULT] " flag
          case $flag in y) USE_BINARY_FOR_LARGE_FILE=.true.;esac
          case $flag in n) USE_BINARY_FOR_LARGE_FILE=.false.;esac

  if [ $RECEIVERS_CAN_BE_BURIED == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Receivers can be buried?                           [$DEFAULT] " flag
          case $flag in y) RECEIVERS_CAN_BE_BURIED=.true.; ;; esac
          case $flag in n) RECEIVERS_CAN_BE_BURIED=.false.; ;; esac

  if [ $PRINT_SOURCE_TIME_FUNCTION == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Print source time function?                        [$DEFAULT] " flag
          case $flag in y) PRINT_SOURCE_TIME_FUNCTION=.true.; ;; esac
          case $flag in n) PRINT_SOURCE_TIME_FUNCTION=.false.; ;; esac

elif [ $type == -s ]
then
echo ""
echo "*** Short version ***"

echo ""
echo "NCHUNKS = 6"
echo ""
    
  DEFAULT=$NEX
  read -p "Number of elements per chunk (1 direction)?      [$DEFAULT] " NEX
          case $NEX in '') NEX=$DEFAULT;esac
	  
  DEFAULT=$NPROC
  read -p "Number of processors per chunk (1 direction)?      [$DEFAULT] " NPROC
          case $NPROC in '') NPROC=$DEFAULT;esac

  DEFAULT=$MODEL
  read -p "Model to be used for simulations?       [$DEFAULT] " MODEL
          case $MODEL in '') MODEL=$DEFAULT;esac

  if [ $OCEANS == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use ocean loading?                                 [$DEFAULT] " flag
          case $flag in y) OCEANS=.true.; ;; esac
          case $flag in n) OCEANS=.false.; ;; esac
	  
  if [ $ELLIPTICITY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use ellipticity?                                   [$DEFAULT] " flag
          case $flag in y) ELLIPTICITY=.true.; ;; esac
          case $flag in n) ELLIPTICITY=.false.; ;; esac

  if [ $TOPOGRAPHY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use topography/bathymetry?                         [$DEFAULT] " flag
          case $flag in y) TOPOGRAPHY=.true.; ;; esac
          case $flag in n) TOPOGRAPHY=.false.; ;; esac
	  
  if [ $GRAVITY == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use self-gravity of Earth?                         [$DEFAULT] " flag
          case $flag in y) GRAVITY=.true.; ;; esac
          case $flag in n) GRAVITY=.false.; ;; esac
	
  if [ $ROTATION == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use rotation of Earth?                             [$DEFAULT] " flag
          case $flag in y) ROTATION=.true.; ;; esac
          case $flag in n) ROTATION=.false.; ;; esac

  if [ $ATTENUATION == '.false.' ]; then DEFAULT=n; else DEFAULT=y; fi
  read -p "Use attenuation?                                   [$DEFAULT] " flag
          case $flag in y) ATTENUATION=.true.; ;; esac
          case $flag in n) ATTENUATION=.false.; ;; esac

  DEFAULT=$RECORD_LENGTH_IN_MINUTES
  read -p "Give record length of seismograms in minutes ?    [$DEFAULT] " RECORD_LENGTH_IN_MINUTES
          case $RECORD_LENGTH_IN_MINUTES in '') RECORD_LENGTH_IN_MINUTES=$DEFAULT;esac

  DEFAULT=$LOCAL_PATH
  read -p " Use LOCAL_PATH=$LOCAL_PATH?                   [y] " flag
          case $flag in
                    n)  read -p "Give LOCAL_PATH!                                       " LOCAL_PATH
                    ;;
          esac

  # This will now be done later in setup_SEM_job
  #test -d $LOCAL_PATH
  #if [ $? != 0 ]; then mkdir $LOCAL_PATH; fi
  #test -d $LOCAL_PATH/seismograms
  #if [ $? != 0 ]; then mkdir $LOCAL_PATH/seismograms; fi
   
fi

echo "" > INPUT_FILES/Par_file_$name
echo "# forward or adjoint simulation" >> INPUT_FILES/Par_file_$name
echo "SIMULATION_TYPE                 = $SIMULATION_TYPE" >> INPUT_FILES/Par_file_$name
echo "NOISE_TOMOGRAPHY                = $NOISE_TOMOGRAPHY" >> INPUT_FILES/Par_file_$name
echo "SAVE_FORWARD                    = $SAVE_FORWARD  # save last frame of forward simulation or not" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# number of chunks (1,2,3 or 6)" >> INPUT_FILES/Par_file_$name
echo "NCHUNKS                         = $NCHUNKS" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# angular width of the first chunk (not used if full sphere with six chunks)" >> INPUT_FILES/Par_file_$name
echo "ANGULAR_WIDTH_XI_IN_DEGREES   = $ANGULAR_WIDTH_XI_IN_DEGREES.d0      # angular size of a chunk" >> INPUT_FILES/Par_file_$name
echo "ANGULAR_WIDTH_ETA_IN_DEGREES  = $ANGULAR_WIDTH_ETA_IN_DEGREES.d0" >> INPUT_FILES/Par_file_$name
echo "CENTER_LATITUDE_IN_DEGREES    = $CENTER_LATITUDE_IN_DEGREES.d0" >> INPUT_FILES/Par_file_$name
echo "CENTER_LONGITUDE_IN_DEGREES   = $CENTER_LONGITUDE_IN_DEGREES.d0" >> INPUT_FILES/Par_file_$name
echo "GAMMA_ROTATION_AZIMUTH        = $GAMMA_ROTATION_AZIMUTH.d0" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# number of elements at the surface along the two sides of the first chunk" >> INPUT_FILES/Par_file_$name
echo "# (must be multiple of 16 and 8 * multiple of NPROC below)" >> INPUT_FILES/Par_file_$name
echo "NEX_XI                          = $NEX" >> INPUT_FILES/Par_file_$name
echo "NEX_ETA                         = $NEX" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# number of MPI processors along the two sides of the first chunk" >> INPUT_FILES/Par_file_$name
echo "NPROC_XI                        = $NPROC" >> INPUT_FILES/Par_file_$name
echo "NPROC_ETA                       = $NPROC" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# 1D models with real structure:" >> INPUT_FILES/Par_file_$name
echo "# 1D_isotropic_prem, 1D_transversely_isotropic_prem, 1D_iasp91, 1D_1066a, 1D_ak135, 1D_ref, 1D_ref_iso, 1D_jp3d,1D_sea99" >> INPUT_FILES/Par_file_$name
echo "#" >> INPUT_FILES/Par_file_$name
echo "# 1D models with only one fictitious averaged crustal layer:" >> INPUT_FILES/Par_file_$name
echo "# 1D_isotropic_prem_onecrust, 1D_transversely_isotropic_prem_onecrust, 1D_iasp91_onecrust, 1D_1066a_onecrust, 1D_ak135_onecrust" >> INPUT_FILES/Par_file_$name
echo "#" >> INPUT_FILES/Par_file_$name
echo "# fully 3D models:" >> INPUT_FILES/Par_file_$name
echo "# s20rts, s40rts, s362ani, s362iso, s362wmani, s362ani_prem, s362ani_3DQ, s362iso_3DQ," >> INPUT_FILES/Par_file_$name
echo "# s29ea, s29ea,sea99_jp3d1994,sea99,jp3d1994,heterogen" >> INPUT_FILES/Par_file_$name
echo "#" >> INPUT_FILES/Par_file_$name
echo "# 3D models with 1D crust: append "_1Dcrust" the the 3D model name" >> INPUT_FILES/Par_file_$name
echo "#                          to take the 1D crustal model from the" >> INPUT_FILES/Par_file_$name
echo "#                          associated reference model rather than the default 3D crustal model " >> INPUT_FILES/Par_file_$name
echo "# e.g. s20rts_1Dcrust, s362ani_1Dcrust, etc." >> INPUT_FILES/Par_file_$name
echo "MODEL                           = $MODEL " >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# parameters describing the Earth model" >> INPUT_FILES/Par_file_$name
echo "OCEANS                          = $OCEANS" >> INPUT_FILES/Par_file_$name
echo "ELLIPTICITY                     = $ELLIPTICITY" >> INPUT_FILES/Par_file_$name
echo "TOPOGRAPHY                      = $TOPOGRAPHY" >> INPUT_FILES/Par_file_$name
echo "GRAVITY                         = $GRAVITY" >> INPUT_FILES/Par_file_$name
echo "ROTATION                        = $ROTATION" >> INPUT_FILES/Par_file_$name
echo "ATTENUATION                     = $ATTENUATION" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# absorbing boundary conditions for a regional simulation" >> INPUT_FILES/Par_file_$name
echo "ABSORBING_CONDITIONS            = $ABSORBING_CONDITIONS" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# record length in minutes" >> INPUT_FILES/Par_file_$name
echo "RECORD_LENGTH_IN_MINUTES        = $RECORD_LENGTH_IN_MINUTES.d0" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# save AVS or OpenDX movies" >> INPUT_FILES/Par_file_$name
echo "#MOVIE_COARSE saves movie only at corners of elements (SURFACE OR VOLUME)" >> INPUT_FILES/Par_file_$name
echo "#MOVIE_COARSE does not work with create_movie_AVS_DX" >> INPUT_FILES/Par_file_$name
echo "MOVIE_SURFACE                   = $MOVIE_SURFACE" >> INPUT_FILES/Par_file_$name
echo "MOVIE_VOLUME                    = $MOVIE_VOLUME" >> INPUT_FILES/Par_file_$name
echo "MOVIE_COARSE                    = $MOVIE_COARSE" >> INPUT_FILES/Par_file_$name
echo "NTSTEP_BETWEEN_FRAMES           = $NTSTEP_BETWEEN_FRAMES" >> INPUT_FILES/Par_file_$name
echo "HDUR_MOVIE                      = $HDUR_MOVIE.d0" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# save movie in volume.  Will save element if center of element is in prescribed volume" >> INPUT_FILES/Par_file_$name
echo "# top/bottom: depth in KM, use MOVIE_TOP = -100 to make sure the surface is stored." >> INPUT_FILES/Par_file_$name
echo "# west/east: longitude, degrees East [-180/180] top/bottom: latitute, degrees North [-90/90]" >> INPUT_FILES/Par_file_$name
echo "# start/stop: frames will be stored at MOVIE_START + i*NSTEP_BETWEEN_FRAMES, where i=(0,1,2..) and iNSTEP_BETWEEN_FRAMES <= MOVIE_STOP" >> INPUT_FILES/Par_file_$name
echo "# movie_volume_type: 1=strain, 2=time integral of strain, 3=\mu*time integral of strain" >> INPUT_FILES/Par_file_$name
echo "# type 4 saves the trace and deviatoric stress in the whole volume, 5=displacement, 6=velocity" >> INPUT_FILES/Par_file_$name
echo "MOVIE_VOLUME_TYPE               = $MOVIE_VOLUME_TYPE" >> INPUT_FILES/Par_file_$name
echo "MOVIE_TOP_KM                    = $MOVIE_TOP_KM" >> INPUT_FILES/Par_file_$name
echo "MOVIE_BOTTOM_KM                 = $MOVIE_BOTTOM_KM" >> INPUT_FILES/Par_file_$name
echo "MOVIE_WEST_DEG                  = $MOVIE_WEST_DEG" >> INPUT_FILES/Par_file_$name
echo "MOVIE_EAST_DEG                  = $MOVIE_EAST_DEG" >> INPUT_FILES/Par_file_$name
echo "MOVIE_NORTH_DEG                 = $MOVIE_NORTH_DEG" >> INPUT_FILES/Par_file_$name
echo "MOVIE_SOUTH_DEG                 = $MOVIE_SOUTH_DEG" >> INPUT_FILES/Par_file_$name
echo "MOVIE_START                     = $MOVIE_START" >> INPUT_FILES/Par_file_$name
echo "MOVIE_STOP                      = $MOVIE_STOP" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# save mesh files to check the mesh" >> INPUT_FILES/Par_file_$name
echo "SAVE_MESH_FILES                 = $SAVE_MESH_FILES" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# restart files (number of runs can be 1, 2 or 3, choose 1 for no restart files)" >> INPUT_FILES/Par_file_$name
echo "NUMBER_OF_RUNS                  = $NUMBER_OF_RUNS" >> INPUT_FILES/Par_file_$name
echo "NUMBER_OF_THIS_RUN              = $NUMBER_OF_THIS_RUN" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# path to store the local database files on each node" >> INPUT_FILES/Par_file_$name
echo "LOCAL_PATH                      = $LOCAL_PATH" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# interval at which we output time step info and max of norm of displacement" >> INPUT_FILES/Par_file_$name
echo "NTSTEP_BETWEEN_OUTPUT_INFO      = $NTSTEP_BETWEEN_OUTPUT_INFO" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# interval in time steps for temporary writing of seismograms" >> INPUT_FILES/Par_file_$name
echo "NTSTEP_BETWEEN_OUTPUT_SEISMOS   = $NTSTEP_BETWEEN_OUTPUT_SEISMOS" >> INPUT_FILES/Par_file_$name
echo "NTSTEP_BETWEEN_READ_ADJSRC      = $NTSTEP_BETWEEN_READ_ADJSRC" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# output format for the seismograms (one can use either or all of the three formats)" >> INPUT_FILES/Par_file_$name
echo "OUTPUT_SEISMOS_ASCII_TEXT       = $OUTPUT_SEISMOS_ASCII_TEXT" >> INPUT_FILES/Par_file_$name
echo "OUTPUT_SEISMOS_SAC_ALPHANUM     = $OUTPUT_SEISMOS_SAC_ALPHANUM" >> INPUT_FILES/Par_file_$name
echo "OUTPUT_SEISMOS_SAC_BINARY       = $OUTPUT_SEISMOS_SAC_BINARY" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# rotate seismograms to Radial-Transverse-Z or use default North-East-Z reference frame" >> INPUT_FILES/Par_file_$name
echo "ROTATE_SEISMOGRAMS_RT           = $ROTATE_SEISMOGRAMS_RT" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# decide if master process writes all the seismograms or if all processes do it in parallel" >> INPUT_FILES/Par_file_$name
echo "WRITE_SEISMOGRAMS_BY_MASTER     = $WRITE_SEISMOGRAMS_BY_MASTER" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# save all seismograms in one large combined file instead of one file per seismogram" >> INPUT_FILES/Par_file_$name
echo "# to avoid overloading shared non-local file systems such as GPFS for instance" >> INPUT_FILES/Par_file_$name
echo "SAVE_ALL_SEISMOS_IN_ONE_FILE    = $SAVE_ALL_SEISMOS_IN_ONE_FILE" >> INPUT_FILES/Par_file_$name
echo "USE_BINARY_FOR_LARGE_FILE       = $USE_BINARY_FOR_LARGE_FILE" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# flag to impose receivers at the surface or allow them to be buried" >> INPUT_FILES/Par_file_$name
echo "RECEIVERS_CAN_BE_BURIED         = $RECEIVERS_CAN_BE_BURIED" >> INPUT_FILES/Par_file_$name
echo "" >> INPUT_FILES/Par_file_$name
echo "# print source time function" >> INPUT_FILES/Par_file_$name
echo "PRINT_SOURCE_TIME_FUNCTION      = $PRINT_SOURCE_TIME_FUNCTION" >> INPUT_FILES/Par_file_$name
echo ""  >> INPUT_FILES/Par_file_$name

recode UTF-8..ASCII INPUT_FILES/Par_file_$name

echo ""
echo "*** Please check new Par_file! ***"

read -n 1 -p "Hit any key to continue! " dummy

echo ""

more INPUT_FILES/Par_file_$name

flag=n

read -p "Par_file ok? [y] " flag_check
    flag=$flag_check
    case $flag_check in '') flag=y; ;; esac

if [ $flag == y ]
then
cp INPUT_FILES/Par_file_$name INPUT_FILES/Par_file
echo ""
echo ""
echo "*** New Par_file created and copied to INPUT_FILES/Par_file! ***"
echo ""
return 0
else
echo ""
echo "*** Please edit and correct Par_file!     ***"
read -p "*** Please enter the editor command to use! " edit_cmd
echo ""
$edit_cmd INPUT_FILES/Par_file_$name
cp INPUT_FILES/Par_file_$name INPUT_FILES/Par_file
echo ""
echo "*** New Par_file created and copied to INPUT_FILES/Par_file! ***"
echo ""
return 0
fi
}

create_SEM_Par_file $1 $2
