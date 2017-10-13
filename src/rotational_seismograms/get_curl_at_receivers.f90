!=====================================================================
!
!          S p e c f e m 3 D  G l o b e  V e r s i o n  4 . 0
!          --------------------------------------------------
!
!          Main authors: Dimitri Komatitsch and Jeroen Tromp
!    Seismological Laboratory, California Institute of Technology, USA
!                 and University of Pau / CNRS, France
! (c) California Institute of Technology and University of Pau / CNRS, November 2007
!
! This program is free software; you can redistribute it and/or modify
! it under the terms of the GNU General Public License as published by
! the Free Software Foundation; either version 2 of the License, or
! (at your option) any later version.
!
! This program is distributed in the hope that it will be useful,
! but WITHOUT ANY WARRANTY; without even the implied warranty of
! MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
! GNU General Public License for more details.
!
! You should have received a copy of the GNU General Public License along
! with this program; if not, write to the Free Software Foundation, Inc.,
! 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
!
!=====================================================================

  use munich

  implicit none

  include 'constants.h'
!  include 'munich.h'

  include 'OUTPUT_FILES/values_from_mesher.h'


  integer, dimension(NGLLX,NGLLY,NGLLZ,NSPEC_CRUST_MANTLE) :: ibool_crust_mantle

  real(kind=CUSTOM_REAL), dimension(NGLLX,NGLLY,NGLLZ,NSPEC_CRUST_MANTLE) :: &
        xix_crust_mantle,xiy_crust_mantle,xiz_crust_mantle,&
        etax_crust_mantle,etay_crust_mantle,etaz_crust_mantle, &
        gammax_crust_mantle,gammay_crust_mantle,gammaz_crust_mantle

  real(kind=CUSTOM_REAL), dimension(NDIM,NGLOB_CRUST_MANTLE) :: displ_crust_mantle

! receiver information
  integer nrec,nrec_local
  integer irec_local
  integer, dimension(nrec) :: ispec_selected_rec
  integer, dimension(nrec_local) :: number_receiver_global
  double precision hlagrange

! timing information for the stations
  double precision, dimension(NDIM,NDIM,nrec) :: nu

! seismograms (including rotations!)
  double precision uxr,uyr,uzr
  real(kind=CUSTOM_REAL), dimension(NDIM,NGLLX,NGLLY,NGLLZ) :: rotations_elem

  integer i,j,k,irec
  integer :: seismo_current

! array with derivatives of Lagrange polynomials and precalculated products
  real(kind=CUSTOM_REAL), dimension(NGLLX,NGLLX) :: hprime_xx
  real(kind=CUSTOM_REAL), dimension(NGLLY,NGLLY) :: hprime_yy
  real(kind=CUSTOM_REAL), dimension(NGLLZ,NGLLZ) :: hprime_zz

  double precision, dimension(nrec_local,NGLLX) :: hxir_store
  double precision, dimension(nrec_local,NGLLY) :: hetar_store
  double precision, dimension(nrec_local,NGLLZ) :: hgammar_store



!----------------------------------------------------------------------------

   do irec_local = 1,nrec_local

! get global number of that receiver
    irec = number_receiver_global(irec_local)

   rotations_elem=ZERO

       call get_curl(rotations_elem,ispec_selected_rec,irec,&
          displ_crust_mantle,ibool_crust_mantle, nrec,&
          xix_crust_mantle,xiy_crust_mantle,xiz_crust_mantle,etax_crust_mantle,etay_crust_mantle,&
          etaz_crust_mantle,gammax_crust_mantle,gammay_crust_mantle,gammaz_crust_mantle,&
          hprime_xx,hprime_yy,hprime_zz)


! perform the general interpolation using Lagrange polynomials
        uxr = ZERO
        uyr = ZERO
        uzr = ZERO

        do k = 1,NGLLZ
          do j = 1,NGLLY
!LRZ
!SOPTION UNROLL(5)
!LRZ
            do i = 1,NGLLX

              hlagrange = hxir_store(irec_local,i)*hetar_store(irec_local,j)*hgammar_store(irec_local,k)

              uxr = uxr + dble(rotations_elem(1,i,j,k))*hlagrange
              uyr = uyr + dble(rotations_elem(2,i,j,k))*hlagrange
              uzr = uzr + dble(rotations_elem(3,i,j,k))*hlagrange

            enddo
          enddo
        enddo

! store North, East and Vertical components

! distinguish whether single or double precision for reals
      if(CUSTOM_REAL == SIZE_REAL) then
        rot_seismograms(:,irec_local,seismo_current) = sngl((nu(:,1,irec)*uxr + &
                          nu(:,2,irec)*uyr + nu(:,3,irec)*uzr))
      else
        rot_seismograms(:,irec_local,seismo_current) = (nu(:,1,irec)*uxr + &
                          nu(:,2,irec)*uyr + nu(:,3,irec)*uzr)
      endif

   enddo   !end of loop over all receivers

!! write the current rotational seismograms
!  if(mod(it,NTSTEP_BETWEEN_OUTPUT_SEISMOS) == 0) then
!    if (SIMULATION_TYPE == 1 .or. SIMULATION_TYPE == 3) then
!      rot_output=.true. 
!       call write_seismograms(myrank,rot_seismograms,number_receiver_global,station_name, &
!              network_name,stlat,stlon,stele,nrec,nrec_local,DT,t0,it_end, &
!              yr_SAC,jda_SAC,ho_SAC,mi_SAC,sec_SAC,t_cmt_SAC, &
!              elat_SAC,elon_SAC,depth_SAC,mb_SAC,ename_SAC,cmt_lat_SAC,cmt_lon_SAC,&
!              cmt_depth_SAC,cmt_hdur_SAC,NSOURCES_SAC,NPROCTOT, &
!              OUTPUT_SEISMOS_ASCII_TEXT,OUTPUT_SEISMOS_SAC_ALPHANUM, &
!              OUTPUT_SEISMOS_SAC_BINARY,ROTATE_SEISMOGRAMS_RT,NTSTEP_BETWEEN_OUTPUT_SEISMOS, &
!              seismo_offset,seismo_current, &
!              it,it_begin,NSTEP,LOCAL_PATH,NUMBER_OF_THIS_RUN)
!    endif
!  endif

end subroutine get_curl_at_receivers
