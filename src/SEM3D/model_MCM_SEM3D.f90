!-------------------------------------------------------------------------------------------------------
subroutine set_model_MCM_params_SEM3D()

  use constants, only: & 
    IMAIN, MAX_STRING_LEN, GRAV, REFERENCE_MODEL_MCM, THREE_D_MODEL_MCM, NDIM

  use shared_input_parameters, only: &
  !  SAVE_MESH_FILES
    ATTENUATION
  use shared_parameters, only: &
    REFERENCE_1D_MODEL,THREE_D_MODEL, &
    HONOR_1D_SPHERICAL_MOHO,CRUSTAL,ONE_CRUST,CASE_3D,TRANSVERSE_ISOTROPY, &
    MODEL_3D_MANTLE_PERTUBATIONS,ANISOTROPIC_3D_MANTLE, &
    ATTENUATION_3D, &
    ANISOTROPIC_INNER_CORE, &
    NCHUNKS

  use shared_parameters, only: SEM3D_1D_PLUS_3D

  use model_MCM_params

  implicit none

  !character(len=MAX_CHAR_MCM) MODEL

  ! In SEM3D, we need to limit the Q values from the MCM to the range specified in mp.h
  ! This is now done in meshfem3D_models_broadcast after the call to
  ! model_MCM_init_parallel()
  !MP_V%LIMIT_Q = .true.

  !call chop_model_MCM(MODEL)
  call read_model_MCM_params()

  ! We are running in SPECFEM3D_GLOBE
  MCM_V%SEM3D = .true.

  ! By default, we are running both 1-D and 3-D wavefields in a single simulation
  SEM3D_1D_PLUS_3D = .true.

  if (SEM3D_1D_PLUS_3D) MCM_V%MCM1D_init = .true.

  !if (SEM3D_1D_PLUS_3D) SEM3D_NF = 2

  if (SEM3D_1D_PLUS_3D .and. NCHUNKS < 6) then
    write(*,*) ' ERROR in set_model_MCM_params_SEM3D:   Parameters SEM3D_1D_PLUS_3D and NCHUNKS are inconsistent!'
    write(*,*) ' !!!!!!!!!!!!!!!!!!!!!!!! !!!!!!!!!!!   NCHUNKS must be 6 in case of SEM3D_1D_PLUS_3D = .true.  !'
    stop 30
  endif

  ! Define defaults
    MODEL_3D_MANTLE_PERTUBATIONS = .false.
    TRANSVERSE_ISOTROPY = .false.
    ANISOTROPIC_3D_MANTLE = .false.
    ANISOTROPIC_INNER_CORE = .false.
    ATTENUATION_3D = .false.


    !MCM_V%READ_LOCAL_CHUNK = .true. ! only read local part of MCM temperature and composition to reduce memory requirements

    !USE_MCM = .true. ! Not used any more

    MCM_V%verbose = .true. 
    MCM_V%IMAIN = IMAIN ! make sure that we output to the same file in case of running within SEM3D

    ! We use REFERENCE_MODEL_MCM in all cases now, we just need to make sure to use PREM later in SEM3D to get the right
    ! attenuation values (for now)
    ! The radii in get_model_parameters_radii are set to PREM values by default, so we do not have to do anything in case of
    ! MCMs in this respect 
    REFERENCE_1D_MODEL = REFERENCE_MODEL_MCM


    MODEL_3D_MANTLE_PERTUBATIONS = MCM_V%MCM_3D

    if (MCM_V%MCM_3D) THREE_D_MODEL = THREE_D_MODEL_MCM


    if (ATTENUATION .neqv. MCM_V%MCM_ATTENUATION) then
        write(*,*) ' ERROR in set_model_MCM_params_SEM3D:   Parameters for attenuation are inconsistent!'
        write(*,*) ' !!!!!!!!!!!!!!!!!!!!!!!! !!!!!!!!!!!   Please adjust parameter file before rerunning the code.'
        stop 30
    endif


    if (MCM_V%MCM_ATTENUATION .and. MCM_V%MCM_3D .and. (.not. MCM_V%MCM3D_1Q)) &
        ATTENUATION_3D = .true.


    ! Options for the crust: C1D1L = 1D prem one layer  (do not honor 1D spherical moho)
    !                        C1D2L = 1D prem two layers (do not honor 1D spherical moho)
    !                                choose this option for comparison of MCM1D to MCM3D with 1D crust
    !                        CPR1L = 1D prem one layer  (honor 1D spherical moho)
    !                        CPR2L = 1D prem two layers (honor 1D spherical moho)
    !                        CRUST = 3D crustal model crust2.0 with ONE_CRUST = .true. (do not honor 1D spherical moho)


    CRUSTAL = MCM_V%USE_CRUST3D
    ONE_CRUST = MCM_V%USE_CRUST1D_ONELAYER
    HONOR_1D_SPHERICAL_MOHO = MCM_V%USE_CRUST1D_PREM

    ! We need the stretching of the crustal elements only
    ! in case of the crustal model
    if (CRUSTAL) then
        CASE_3D   = .true.
        ONE_CRUST = .true.
    endif

    ! values of MP_MODEL,COMPOSITIONAL_MODEL and CRUSTAL
    ! are now set in meshfem3D.f90 in order to prevent 
    ! changing all the calls to read_compute_parameters.f90

    ! This is now done in meshfem3D_models_broadcast after the call to
    ! model_MCM_init_parallel()
    !if (SAVE_MESH_FILES) MCM_V%MCM1D_init=.true.

end subroutine set_model_MCM_params_SEM3D


!-------------------------------------------------------------------------------------------------------
subroutine model_MCM_mantle_SEM3D(MODEL_3D_MANTLE_PERTUBATIONS,r_used,x,y,z,vs,vp,rho,Qkappa,Qmu)

  use constants, only: ZERO, PI, GRAV

  use shared_compute_parameters, only: R_EARTH, RHOAV

  implicit none

  logical, intent(in) :: MODEL_3D_MANTLE_PERTUBATIONS
  double precision, intent(in) :: r_used,x,y,z
  double precision, intent(out) :: vs,vp,rho
  double precision :: Qkappa, Qmu

  double precision :: x_scaled,y_scaled,z_scaled

  double precision scaleval


  vp = ZERO
  vs = ZERO
  rho = ZERO

  ! Scale x,y,z coordinates to the radius actually used, which is import especially 
  ! in the case of CRUSTAL (extension of mantle values above Moho before assigning the crustal values
  x_scaled = x ! copy to new variables before scaling to keep old values in x, y and z
  y_scaled = y
  z_scaled = z
  call rescale_xyz(r_used,x_scaled,y_scaled,z_scaled)
    
  call model_MCM(MODEL_3D_MANTLE_PERTUBATIONS,x_scaled,y_scaled,z_scaled,vs,vp,rho,Qkappa,Qmu) 

! non-dimensionalize
! time scaling (s^{-1}) is done with scaleval
  scaleval=dsqrt(PI*GRAV*RHOAV)
  rho=rho*1000.0d0/RHOAV
  vp=vp*1000.0d0/(R_EARTH*scaleval)
  vs=vs*1000.0d0/(R_EARTH*scaleval)

end subroutine model_MCM_mantle_SEM3D

!-------------------------------------------------------------------------------------------------------
subroutine model_MCM_SEM3D(r_used,x,y,z,rho,vp,vs,Qkappa,Qmu,MODEL_3D_MANTLE_PERTUBATIONS)

  use constants, only: SUPPRESS_CRUSTAL_MESH

  use shared_parameters, only: R_EARTH,RMOHO,RCMB,CRUSTAL,ONE_CRUST

  !use meshfem3D_par, only: idoubling

  implicit none

! given a normalized radius r, gives the non-dimensionalized density rho,
! speeds vp and vs, and the quality factors Qkappa and Qmu

  logical MODEL_3D_MANTLE_PERTUBATIONS
  
  double precision r,r_used,x,y,z,rho,drhodr,vp,vs,Qkappa,Qmu

  integer, parameter :: idoubling = 0 ! just used as a dummy here

  ! Uses r_used now

  ! First compute current radius
  r = dsqrt(x**2 + y**2 + z**2)

  ! strip the crust and replace it with mantle
  if (SUPPRESS_CRUSTAL_MESH .and. r >= RMOHO/R_EARTH) then
      r_used = 0.999999d0*RMOHO/R_EARTH
  endif

   !! Get PREM attenuation values in the mantle if needed
   !if (ATTENUATION .or. r <= RCMB/R_EARTH .or. r >= RMOHO/R_EARTH) then
   !endif ! ATTENUATION .or. ...

   ! New version with varying attenuation profiles in MCM
   ! If we are in the crust or in the core we take the values
   ! from PREM
   if (r_used <= RCMB/R_EARTH .or. r_used >= RMOHO/R_EARTH) then

    ! isotropic PREM model
    call model_prem_iso(r,rho,drhodr,vp,vs,Qkappa,Qmu,idoubling,CRUSTAL, &
                ONE_CRUST,.false.) ! last parameter here is check_doubling_flag

   
  ! Get values for the mantle convection model only if we are in the mantle. 
  elseif(r_used > RCMB/R_EARTH .and. r_used < RMOHO/R_EARTH) then

    call model_MCM_mantle_SEM3D(MODEL_3D_MANTLE_PERTUBATIONS,r_used,x,y,z,vs,vp,rho,Qkappa,Qmu)


  endif  ! r > RCMB/R_EARTH .and. r < RMOHO/R_EARTH
  
end subroutine model_MCM_SEM3D

!-------------------------------------------------------------------------------------------

subroutine model_MCM_atten3D_SEM3D(r_used,x,y,z,Qmu)

  use MP_params

  use shared_parameters, only: R_EARTH,RCMB,RICB

  implicit none

  double precision, intent(in) :: r_used,x,y,z
  double precision, intent(out) :: Qmu

  double precision :: x_scaled,y_scaled,z_scaled

  double precision :: Qkappa,Qkappa_1D,Qmu_1D


  if (r_used .le. RICB/R_EARTH) then
    ! we are in the inner core:
    Qmu = Qmu_prem_IC

  elseif (r_used .gt. RICB/R_EARTH .and. r_used .le. RCMB/R_EARTH) then
    ! we are in the outer core:
    Qmu = Qmu_prem_OC

  else
    ! we are in the mantle:

    ! Scale x,y,z coordinates to the r_used actually used, which is import especially 
    ! in the case of CRUSTAL (extension of mantle values above Moho before assigning the crustal values
    x_scaled = x ! copy to new variables before scaling to keep old values in x, y and z
    y_scaled = y
    z_scaled = z
    call rescale_xyz(r_used,x_scaled,y_scaled,z_scaled)
    
    call model_MCM_Q(x_scaled,y_scaled,z_scaled,Qkappa,Qkappa_1D,Qmu,Qmu_1D)

  endif

end subroutine model_MCM_atten3D_SEM3D

!-------------------------------------------------------------------------------------------

subroutine model_MCM_attenuation_setup_SEM3D(R_vec_MP,Qmu_vec_MP)

  use MP_params

  use shared_parameters, only: R_EARTH,RICB

  implicit none

  integer :: m,n
  double precision, dimension(nR_MP_Q) :: R_vec_MP
  double precision, dimension(nR_MP_Q) :: Qmu_vec_MP


  ! define radius- & Q-vector:
  do m = 1, nD_MP_max
    R_vec_MP(m) = R_EARTH - (MP_V%D_vec_MP(m) * 1000d0)
    Qmu_vec_MP(m) = MP_V%Qmu_vec_MP(m)

  end do
  R_vec_MP(nD_MP_max+1) = R_vec_MP(nD_MP_max)
  R_vec_MP(nD_MP_max+2) = RICB
  R_vec_MP(nD_MP_max+3) = RICB
  R_vec_MP(nD_MP_max+4) = 0.0d0 ! center of Earth

  Qmu_vec_MP(nD_MP_max+1) = Qmu_prem_OC
  Qmu_vec_MP(nD_MP_max+2) = Qmu_prem_OC
  Qmu_vec_MP(nD_MP_max+3) = Qmu_prem_IC
  Qmu_vec_MP(nD_MP_max+4) = Qmu_prem_IC

  forall (n=1:size(R_vec_MP)) R_vec_MP(n:n) = R_vec_MP(size(R_vec_MP)-n+1:size(R_vec_MP)-n+1)
  forall (n=1:size(Qmu_vec_MP)) Qmu_vec_MP(n:n) = Qmu_vec_MP(size(Qmu_vec_MP)-n+1:size(Qmu_vec_MP)-n+1)

end subroutine model_MCM_attenuation_setup_SEM3D

!--------------------------------------------------------------------------

subroutine get_centroid_of_proc_SEM3D()

  use model_MCM_params

  use meshfem3D_par, only: myrank,nproctot,nspec,xstore,ystore,zstore,&
                           NGLLX,NGLLY,NGLLZ,IREGION_CRUST_MANTLE

  use regions_mesh_par2, only: iboun

  implicit none

  integer ispec, i, j
  integer n

  double precision, dimension(1:count(iboun(6,:))*4) :: x,y,z

  double precision, dimension(3) :: xyz_cop

  n = 0
  do ispec = 1,nspec!NSPEC(IREGION_CRUST_MANTLE)
! only if at the surface (top plane)
  if (iboun(6,ispec)) then

    do i=1,NGLLX,NGLLX-1
      do j=1,NGLLY,NGLLY-1
      
        n = n + 1
        x(n)=xstore(i,j,NGLLZ,ispec)
        y(n)=ystore(i,j,NGLLZ,ispec)
        z(n)=zstore(i,j,NGLLZ,ispec)

        !! Check that we are really at the surface
        !if (dsqrt(x(n)**2 + y(n)**2 + z(n)**2) .ne. 1.0) & 
        !write(*,'(a,e25.16)') '# Node is not at the surface in gcp_SEM3D: ',dsqrt(x(n)**2 + y(n)**2 + z(n)**2)

      enddo
    enddo

  endif
  enddo

  if (n /= count(iboun(6,:))*4) &
    call exit_MPI(myrank,' Something is wrong with the number of points in get_centroid_of_proc_SEM3D()')

  call get_centroid_of_proc(nproctot,x,y,z,n,xyz_cop)

  !write(*,'(a,e25.16)') '# Radius of cop in gcp_SEM3D: ',dsqrt(xyz_cop(1)**2 + xyz_cop(2)**2 + xyz_cop(3)**2)

  MCM_V%xyz_cop = sngl(xyz_cop)

end subroutine get_centroid_of_proc_SEM3D


