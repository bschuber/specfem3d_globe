program test_mcm

include 'src/mcm.h'
include 'src/constants.h'

integer i

double precision r,theta,phi,vsv,vsh,vpv,vph,rho,vs,vp

character(len=256) MCM_MODEL

theta = 0!PI/2
phi = 0!PI/2

MCM_MODEL='c210.014'
MCM_V%MP_MODEL = MP_MODEL_STIXRUDE
MCM_V%COMPOSITIONAL_MODEL = COMPOSITIONAL_MODEL_PYROLITE
MCM_V%lmax=180

!call read_MCM_1D(MCM_V,MCM_MODEL)
call read_mantle_convection_model(MCM_V,MCM_MODEL)
call read_MP_DATA_Stixrude(MCM_V)

do i=1,nr_MCM+1
!do i=1,1000

r = MCM_V%rshl(i)/MCM_V%rshl(1)
!r = (6370 - (i-1)*(6370-3480)/nr_MCM)/6370.

 call get_MCM_1D(r,rho,vp,vs,MCM_V)
 call mantle_convection_model(r,theta,phi,vsh,vsv,vph,vpv,rho,MCM_V)

 write(*,'(4f12.5)')&
 !r*6370,theta,phi,(vsv/1000.*(R_EARTH*dsqrt(PI*GRAV*RHOAV))-vs)/vs
 !!r*6370,theta,phi,vsv/1000.*(R_EARTH*dsqrt(PI*GRAV*RHOAV))

 r*6370,vsv/1000.*(R_EARTH*dsqrt(PI*GRAV*RHOAV)),vs/1000.*(R_EARTH*dsqrt(PI*GRAV*RHOAV))
 !r*6370,theta,phi,vsv/1000.*(R_EARTH*dsqrt(PI*GRAV*RHOAV))

enddo

end program test_mcm


