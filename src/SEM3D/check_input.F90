program check_input

  !use munich !for additional munich stuff             ! LMU BS BS
  use constants
  use shared_parameters

#ifdef USE_MCM
  use model_MCM_params
#endif

  implicit none

!  !character(len=256) MCM_MODEL
!
! proc numbers for MPI
  integer sizeprocs

  character(len=150) dummystring

  integer ios,icounter,nrec


!__________________________________________________________________________

! ************** PROGRAM STARTS HERE **************

write(ISTANDARD_OUTPUT,*) ''
write(ISTANDARD_OUTPUT,*) ' *** CHECKING INPUT for SPECFEM3D! *** '
write(ISTANDARD_OUTPUT,*) ''


! read the parameter file and compute additional parameters
  call read_compute_parameters()

! LMU BS BS begin
#ifdef USE_MCM
  if(MODEL == 'mcm' .or. MODEL == 'MCM') then

    ! read_model_MCM_params() is called from set_model_MCM_params_SEM3D()
    !!call read_model_MCM_params()
    !MCM_V%MODEL=MCM_MODEL
    MCM_V%check_input=.true.
    MCM_V%verbose = .true.
    MCM_V%IMAIN = ISTANDARD_OUTPUT !IMAIN
    !call model_MCM_init_serial() ! We only need to call model_MCM_init() here (not ...init_serial,
                                  ! as otherwise read_model_MCM_params() is called again
    call model_MCM_init()


    ! set_model_MCM_params_SEM3D() is called during read_compute_parameters()
    !!call set_model_MCM_params_SEM3D()

    if(MODEL_3D_MANTLE_PERTUBATIONS .and. THREE_D_MODEL == THREE_D_MODEL_MCM) then

      write(ISTANDARD_OUTPUT,*) '' ! information on MCM
      write(ISTANDARD_OUTPUT,*) 'incorporating 3-D mantle convection model (MCM)'
    else
      write(ISTANDARD_OUTPUT,*) '' ! information on MCM_1D is also printed to output
      write(ISTANDARD_OUTPUT,*) 'using spherical symmetric 1-D average of MCM'
    endif

    if(CRUSTAL) then
      write(ISTANDARD_OUTPUT,*) ''
      write(ISTANDARD_OUTPUT,*) 'incorporating 3D crustal model on top'
      write(ISTANDARD_OUTPUT,*) ''
    endif

    MCM_V%verbose=.false.
  endif
! LMU BS BS end
#endif

sizeprocs=NPROCTOT 

!write(ISTANDARD_OUTPUT,*) NPROCTOT

! BS BS 16.12.2013
! Now we do not check the number of processes inside check_input.f90 any more
!! check that the code is running with the requested nb of processes
!  if(sizeprocs /= NPROCTOT) stop 'wrong number of MPI processes'

    write(ISTANDARD_OUTPUT,*) 'There are ',sizeprocs,' MPI processes'
    write(ISTANDARD_OUTPUT,*) 'Processes are numbered from 0 to ',sizeprocs-1
    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) 'There are ',NEX_XI,' elements along xi in each chunk'
    write(ISTANDARD_OUTPUT,*) 'There are ',NEX_ETA,' elements along eta in each chunk'
    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) 'There are ',NPROC_XI,' slices along xi in each chunk'
    write(ISTANDARD_OUTPUT,*) 'There are ',NPROC_ETA,' slices along eta in each chunk'
    write(ISTANDARD_OUTPUT,*) 'There is a total of ',NPROC,' slices in each chunk'
    write(ISTANDARD_OUTPUT,*) 'There are ',NCHUNKS,' chunks in the global mesh'
    write(ISTANDARD_OUTPUT,*) 'There is a total of ',NPROCTOT,' slices in the global mesh'
    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) 'NGLLX = ',NGLLX
    write(ISTANDARD_OUTPUT,*) 'NGLLY = ',NGLLY
    write(ISTANDARD_OUTPUT,*) 'NGLLZ = ',NGLLZ

    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) 'Shape functions defined by NGNOD = ',NGNOD,' control nodes'
    write(ISTANDARD_OUTPUT,*) 'Surface shape functions defined by NGNOD2D = ',NGNOD2D,' control nodes'
    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) ''

! one doubling layer in outer core (block size multiple of 8)
    if(mod(NEX_PER_PROC_XI,8) /= 0) stop 'NEX_PER_PROC_XI must be a multiple of 8 for outer core doubling'
    if(mod(NEX_PER_PROC_ETA,8) /= 0) stop 'NEX_PER_PROC_ETA must be a multiple of 8 for outer core doubling'

! check that number of elements per processor is the same in both directions
  if(NCHUNKS > 2 .and. NEX_PER_PROC_XI /= NEX_PER_PROC_ETA) &
    stop 'must have the same number of elements per processor in both directions for more than two chunks'


!call get_cmt(yr,jda,ho,mi,sec,t_cmt,hdur,elat,elon,depth,moment_tensor,DT,NSOURCES,min_tshift_cmt_original)

!  if (NSOURCES > 1 .and. minval(t_cmt) /= 0.) stop 'one t_cmt must be zero, others must be positive'


!IIN=821

  open(unit=IIN,file='DATA/STATIONS',status='old')

icounter=0
ios=0
  do while(ios == 0)
    read(IIN,"(a)",iostat=ios) dummystring
    if(ios == 0) icounter = icounter + 1
  enddo

  nrec = icounter

  close(IIN)

    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) 'Total number of receivers = ',nrec
    write(ISTANDARD_OUTPUT,*) ''

  if(nrec < 1) stop 'need at least one receiver'


    write(ISTANDARD_OUTPUT,*) ''
    write(ISTANDARD_OUTPUT,*) 'Total number of samples for seismograms = ',NSTEP
    write(ISTANDARD_OUTPUT,*) ''



!! define correct time steps if restart files
!  if(NUMBER_OF_RUNS < 1 .or. NUMBER_OF_RUNS > 3) stop 'number of restart runs can be 1, 2 or 3'
!  if(NUMBER_OF_THIS_RUN < 1 .or. NUMBER_OF_THIS_RUN > NUMBER_OF_RUNS) stop 'incorrect run number'

  !INQUIRE(file='./OUTPUT_FILES/.',exist=ext)
  !if (.not. ext) stop ' Directory "OUTPUT_FILES" does not exist! '

  !INQUIRE(file='Visualization',exist=ext)
  !if (.not. ext) stop ' Directory "Visualization" does not exist! '

  !INQUIRE(file=trim(LOCAL_PATH),exist=ext)
  !if (.not. ext) then
  !  write(ISTANDARD_OUTPUT,*) ' Directory ',trim(LOCAL_PATH),' does not exist! '
  !  stop
  !endif


!  if (NSOURCES==1 .and. hdur(1) /= 5.*DT) then
!    if (.not.(MOVIE_SURFACE .or. MOVIE_VOLUME)) then
!
!    write(ISTANDARD_OUTPUT,*) ''
!    write(*,'(a,f5.2,a)') ' *** Half duration of source time function is  ',hdur(1),' ! *** '
!
!    write(ISTANDARD_OUTPUT,*) ''
!    write(ISTANDARD_OUTPUT,*) ' Maybe better change half duration to 0.0 (no movies are created)! '
!    endif
!  else
!    write(ISTANDARD_OUTPUT,*) ''
!    write(*,'(a,f8.3,a)') ' *** Half duration of source time function is  ',hdur(1),' ! --> ~Delta Peak! *** '
!
!  endif


  write(ISTANDARD_OUTPUT,*) ''
  write(ISTANDARD_OUTPUT,*) ' *** CHECK INPUT was SUCCESFUL! *** '
  write(ISTANDARD_OUTPUT,*) ''

end program check_input

