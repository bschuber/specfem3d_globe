
! include file for munich rotational seismograms used in specfem3D.f90,

! variables needed to computed the rotational seismograms in munich_get_curl.f90

  double precision uxr,uyr,uzr

  real(kind=CUSTOM_REAL), dimension(NDIM,NGLLX,NGLLY,NGLLZ) :: rotations_elem ! LMU BS BS

