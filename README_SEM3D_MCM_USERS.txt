Important commands:
### how to create and submit a job with SEM3D
setup_SEM_job <job_name>
--> this calls a setup script that defines the input and creates the needed directories and files 

### how to create and NOT submit a job with SEM3D (useful when you want to check setup scripts) 
setup_SEM_job -d <job_name>
# if your calling setup_SEM_job in an already existing SEM3D run directory, 
# then a subrun can be created that takes over the input files of the root directory
# in this case it might be useful to use the -d flag and check the files before submitting the job with the next script

### how to submit an existing job file ( currently a slurm batch script called job_run_SEM3D )
# 1: what part of SEM3D mesher/solver/both
# 2: -b/--batch-script or -i/--interactive
# 3: call configure? false/true
# 4: recompile the code with makefile? false/true 
# 5: name of the job file
Examples:
check_and_submit both -b true true job_run_SEM3D # this is called when using setup_SEM_job and directly submitting a new job with both mesher and solver runs
check_and_submit mesher -b true true job_run_SEM3D # only run the mesher, this can be useful if you use NUMBER_OF_SIMULTANEOUS_RUNS>=1 (DATA/Par_file)
check_and_submit solver -b false false job_run_SEM3D # after calling the mesher you might want to start a new job that reads the mesh and only run the solver

### how to work with event catalogs that can be used in setup_SEM_job
# event catalgos can be used to keep track of job submissions when simulating hundreds of quakes 
# a python script helps to analyze the catalog files, that are *.ini files 
# catalogs have to start with a section [META],followed by sections [CMTSOLUTION_*]: 
###Example + [possible content of lines in sections]:

	[META]
	JOB = "SOLAZ16 catalog, accuracy T=18s" [some comment]
	NR_EVENTS = 4297 [number of events]
	MODEL = "MCM3D00_MPC17_XPYROLITE_AC-PREM-a026-E424_C1D2L_S09-M2" [model name]
	CMT_SRC = "/hppfs/work/pr48ca/lu24ziq4/GEODYNAMICS/SEMCM_DATA/CMT_DATABASE/CMT_CATALOG_SOLA_Z16" [source of the CMT files]
	STATION_SRC = "/dss/dsshome1/09/di82tuz/work/SEMCM/SEM3D/DATA/STATIONS_DATABASE/STATIONS_SOLA_Z16D20_plus_ISC_EHB_DEC21_OPEN_plus_10000_EQUIDIST_GoldenSpiral" [source of the station file]

	[CMTSOLUTION_010100B]
	status = /hppfs/work/pr48ca/di82tuz/RUNS_SEM3D/SOLAZ16_MCM_MPC17_XPYROLITE_AC-PREM-a026-E424_C1D2L_S09-M2i [idle, or run directory + ""/running/queuing/completed]
	time_status = 2022-01-08T11:28:06Z 
	submitted = 3D1D [None, 1D, 3D, 3D1D, MODEL]
	time_submitted = 2022-01-07T19:26:27Z
	finished = 3D1D [None, 1D, 3D, 3D1D, MODEL]
	time_finished = 2022-01-08T11:28:06Z
	ACTA_run = false [Done]

        [CMTSOLUTION_...] 
        ...       

###Examples:
### how to check which of the CMTSOLUTIONS files' jobs have failed   
python ${SEM_HOME}/utils/SEMCM/handle_event_catalog.py --file "catalog.ini" --usage "get_CMTSOLUTIONS_status" --status="failed" --directory="$(pwd -P)"
### how to get CMTSOLUTIONS that are next in the catalog that have not been included in a SEM3D run directory yet
python ${SEM_HOME}/utils/SEMCM/handle_event_catalog.py --file "catalog.ini" --usage "get_CMTSOLUTIONS_2_submit" -n 20
### how to update a single field for some CMTSOLUTION entries in the catalog 
python ${SEM_HOME}/utils/SEMCM/handle_event_catalog.py --file "catalog.ini" --usage "update_catalog_submitted" --status "None" --cmts "CMTSOLUTION_A,CMTSOLUTION_B"

# -f / --file: name of the catalog, always necessary
# -u / --usage: "update_catalog_status","update_catalog_submitted","update_catalog_finished",
                "update_catalog_ACTA_run", "print_catalog_meta",
                "get_CMTSOLUTIONS_2_submit","get_CMTSOLUTIONS", "get_CMTSOLUTIONS_finished",
                "get_CMTSOLUTIONS_submitted"
                # all update_catalog*, change the catalog according to the --status flag, for cmts given by the --cmt flag
                # get_CMTSOLUTIONS_2_submit, searches for CMTSOLUTIONS that are not yet in a SEM3D run directory, use together with flag --number
                # get_CMTSOLUTIONS, searches for CMTSOLUTIONS in a given SEM3D run directory ( use flag --directory) and according to a given status, also possible with -n   
 
# -s / --status: status of the field and CMTSOLUTIONS for which you want to get information
# -d / --directory: limit searches for CMT files to a given SEM3D directory, this helpful if you already inlcuded some CMT files 
                    in a job, and only want to check their status
# -c / --cmts: list of cmts for which you want to get information, comma seperated, e.g. --cmts "CMTSOLUTION_A, CMTSOLUTION_B"
# -n / -- number: if no cmts are given, in can be useful to define a number of CMTS that are picked
# -m / --manual: some of the methods in --usages change more than one field in the catalog, if you want to specifically change a single field use this flag
                 
 
