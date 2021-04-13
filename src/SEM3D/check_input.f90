program check_input

  !use munich !for additional munich stuff             ! LMU BS BS
  use constants
  use shared_parameters

  use model_MCM_params

  implicit none

!  !character(len=256) MCM_MODEL
!
! proc numbers for MPI
  integer sizeprocs

  character(len=150) dummystring

  integer ios,icounter,nrec


!__________________________________________________________________________

! ************** PROGRAM STARTS HERE **************

write(*,*) ''
write(*,*) ' *** CHECKING INPUT for SPECFEM3D! *** '


! read the parameter file and compute additional parameters
  call read_compute_parameters()

!! count the total number of sources in the CMTSOLUTION file
!  call count_number_of_sources(NSOURCES)
!
!allocate(t_cmt(NSOURCES),hdur(NSOURCES),elat(NSOURCES),elon(NSOURCES),depth(NSOURCES))
!allocate(moment_tensor(6,NSOURCES))

! LMU BS BS begin
  if(MODEL == 'mcm' .or. MODEL == 'MCM') then

    call read_model_MCM_params()
    !MCM_V%MODEL=MCM_MODEL
    MCM_V%check_input=.true.
    MCM_V%verbose = .true.
    MCM_V%IMAIN = IMAIN
    call model_MCM_init_serial()


    call set_model_MCM_params_SEM3D()

    if(ISOTROPIC_3D_MANTLE .and. THREE_D_MODEL == THREE_D_MODEL_MCM) then

      !read(unit=MODEL(4:7),fmt='(i4.4)') MCM_V%lmax

      write(*,*) ! information on MCM 
      write(*,*) 'incorporating 3-D mantle '
      write(*,*) 'convection structure'
    else
      write(*,*) ! information on MCM_1D is also printed to output
      write(*,*) 'using spherical symmetric 1D aver-'
      write(*,*) 'age of mantle convection structure'
    endif

    if(CRUSTAL) then
      write(*,*)
      write(*,*) 'incorporating 3D crustal model'
      write(*,*) 'on top'
    endif

    MCM_V%verbose=.false.
  endif
! LMU BS BS end


sizeprocs=NPROCTOT 

write(*,*) NPROCTOT

! BS BS 16.12.2013
! Now we do not check the number of processes inside check_input.f90 any more
!! check that the code is running with the requested nb of processes
!  if(sizeprocs /= NPROCTOT) stop 'wrong number of MPI processes'

    write(*,*) 'There are ',sizeprocs,' MPI processes'
    write(*,*) 'Processes are numbered from 0 to ',sizeprocs-1
    write(*,*)
    write(*,*) 'There are ',NEX_XI,' elements along xi in each chunk'
    write(*,*) 'There are ',NEX_ETA,' elements along eta in each chunk'
    write(*,*)
    write(*,*) 'There are ',NPROC_XI,' slices along xi in each chunk'
    write(*,*) 'There are ',NPROC_ETA,' slices along eta in each chunk'
    write(*,*) 'There is a total of ',NPROC,' slices in each chunk'
    write(*,*) 'There are ',NCHUNKS,' chunks in the global mesh'
    write(*,*) 'There is a total of ',NPROCTOT,' slices in the global mesh'
    write(*,*)
    write(*,*) 'NGLLX = ',NGLLX
    write(*,*) 'NGLLY = ',NGLLY
    write(*,*) 'NGLLZ = ',NGLLZ

    write(*,*)
    write(*,*) 'Shape functions defined by NGNOD = ',NGNOD,' control nodes'
    write(*,*) 'Surface shape functions defined by NGNOD2D = ',NGNOD2D,' control nodes'
    write(*,*)
    write(*,*)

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

!  write(*,*) icounter,nrec
!if (icounter /= nrec) stop ' Something is wrong with number of receivers in DATA/STATIONS!'
  nrec = icounter


  close(IIN)

    write(*,*)
    write(*,*) 'Total number of receivers = ',nrec
    write(*,*)

  if(nrec < 1) stop 'need at least one receiver'


    write(*,*)
    write(*,*) 'Total number of samples for seismograms = ',NSTEP
    write(*,*)



!! define correct time steps if restart files
!  if(NUMBER_OF_RUNS < 1 .or. NUMBER_OF_RUNS > 3) stop 'number of restart runs can be 1, 2 or 3'
!  if(NUMBER_OF_THIS_RUN < 1 .or. NUMBER_OF_THIS_RUN > NUMBER_OF_RUNS) stop 'incorrect run number'

  !INQUIRE(file='./OUTPUT_FILES/.',exist=ext)
  !if (.not. ext) stop ' Directory "OUTPUT_FILES" does not exist! '

  !INQUIRE(file='Visualization',exist=ext)
  !if (.not. ext) stop ' Directory "Visualization" does not exist! '

  !INQUIRE(file=trim(LOCAL_PATH),exist=ext)
  !if (.not. ext) then
  !  write(*,*) ' Directory ',trim(LOCAL_PATH),' does not exist! '
  !  stop
  !endif


!  if (NSOURCES==1 .and. hdur(1) /= 5.*DT) then
!    if (.not.(MOVIE_SURFACE .or. MOVIE_VOLUME)) then
!
!    write(*,*) ''
!    write(*,'(a,f5.2,a)') ' *** Half duration of source time function is  ',hdur(1),' ! *** '
!
!    write(*,*) ''
!    write(*,*) ' Maybe better change half duration to 0.0 (no movies are created)! '
!    endif
!  else
!    write(*,*) ''
!    write(*,'(a,f8.3,a)') ' *** Half duration of source time function is  ',hdur(1),' ! --> ~Delta Peak! *** '
!
!  endif


  write(*,*) ''
  write(*,*) ' *** CHECK INPUT was SUCCESFUL! *** '
  write(*,*) ''

end program check_input

