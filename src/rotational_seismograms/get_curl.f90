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

  subroutine get_curl(rotations_elem,ispec_selected_rec,irec,&
          displ,ibool, nrec, & !nrec_local,&
          xix,xiy,xiz,etax,etay,etaz,gammax,gammay,gammaz, &
          hprime_xx,hprime_yy,hprime_zz)

  implicit none

  include "constants.h"

! include values created by the mesher
! done for performance only using static allocation to allow for loop unrolling
  include "OUTPUT_FILES/values_from_mesher.h"

  integer irec,nrec

  integer, dimension(nrec) :: ispec_selected_rec

! displacement and acceleration
  real(kind=CUSTOM_REAL), dimension(NDIM,NGLOB_CRUST_MANTLE) :: displ

! arrays with mesh parameters per slice
  integer, dimension(NGLLX,NGLLY,NGLLZ,NSPEC_CRUST_MANTLE) :: ibool
  real(kind=CUSTOM_REAL), dimension(NGLLX,NGLLY,NGLLZ,NSPEC_CRUST_MANTLE) :: &
        xix,xiy,xiz,etax,etay,etaz,gammax,gammay,gammaz

! array with derivatives of Lagrange polynomials and precalculated products
  real(kind=CUSTOM_REAL), dimension(NGLLX,NGLLX) :: hprime_xx
  real(kind=CUSTOM_REAL), dimension(NGLLY,NGLLY) :: hprime_yy
  real(kind=CUSTOM_REAL), dimension(NGLLZ,NGLLZ) :: hprime_zz

! x y and z contain r theta and phi
  real(kind=CUSTOM_REAL), dimension(NDIM,NGLLX,NGLLY,NGLLZ) :: rotations_elem

  integer ispec,iglob
  integer i,j,k,l

  real(kind=CUSTOM_REAL) xixl,xiyl,xizl,etaxl,etayl,etazl,gammaxl,gammayl,gammazl,jacobianl
  real(kind=CUSTOM_REAL) duxdxl,duxdyl,duxdzl,duydxl,duydyl,duydzl,duzdxl,duzdyl,duzdzl

  real(kind=CUSTOM_REAL) hp1,hp2,hp3

  real(kind=CUSTOM_REAL) tempx1l,tempx2l,tempx3l
  real(kind=CUSTOM_REAL) tempy1l,tempy2l,tempy3l
  real(kind=CUSTOM_REAL) tempz1l,tempz2l,tempz3l


    ispec=ispec_selected_rec(irec)

    do k=1,NGLLZ ! changed to test comparison with array-derived rotations (problems with vertical gradients at free surface?)
!    do k=1,NGLLZ-1 ! changed back to old version
      do j=1,NGLLY
        do i=1,NGLLX

          tempx1l = 0._CUSTOM_REAL
          tempx2l = 0._CUSTOM_REAL
          tempx3l = 0._CUSTOM_REAL

          tempy1l = 0._CUSTOM_REAL
          tempy2l = 0._CUSTOM_REAL
          tempy3l = 0._CUSTOM_REAL

          tempz1l = 0._CUSTOM_REAL
          tempz2l = 0._CUSTOM_REAL
          tempz3l = 0._CUSTOM_REAL


!SOPTION UNROLL(5)
          do l=1,NGLLX
            hp1 = hprime_xx(i,l)
            iglob = ibool(l,j,k,ispec)
            tempx1l = tempx1l + displ(1,iglob)*hp1
            tempy1l = tempy1l + displ(2,iglob)*hp1
            tempz1l = tempz1l + displ(3,iglob)*hp1
 !!! can merge these loops because NGLLX = NGLLY = NGLLZ         enddo

!SOPTION UNROLL(5)
!!! can merge these loops because NGLLX = NGLLY = NGLLZ          do l=1,NGLLY
            hp2 = hprime_yy(j,l)
            iglob = ibool(i,l,k,ispec)
            tempx2l = tempx2l + displ(1,iglob)*hp2
            tempy2l = tempy2l + displ(2,iglob)*hp2
            tempz2l = tempz2l + displ(3,iglob)*hp2
 !!! can merge these loops because NGLLX = NGLLY = NGLLZ         enddo

!SOPTION UNROLL(5)
!!! can merge these loops because NGLLX = NGLLY = NGLLZ          do l=1,NGLLZ
            hp3 = hprime_zz(k,l)
            iglob = ibool(i,j,l,ispec)
            tempx3l = tempx3l + displ(1,iglob)*hp3
            tempy3l = tempy3l + displ(2,iglob)*hp3
            tempz3l = tempz3l + displ(3,iglob)*hp3
          enddo

!         get derivatives of ux, uy and uz with respect to x, y and z

          xixl = xix(i,j,k,ispec)
          xiyl = xiy(i,j,k,ispec)
          xizl = xiz(i,j,k,ispec)
          etaxl = etax(i,j,k,ispec)
          etayl = etay(i,j,k,ispec)
          etazl = etaz(i,j,k,ispec)
          gammaxl = gammax(i,j,k,ispec)
          gammayl = gammay(i,j,k,ispec)
          gammazl = gammaz(i,j,k,ispec)
          !jacobianl = jacobian(i,j,k,ispec)          ! LMU BS BS old version

! compute the jacobian
          jacobianl = 1._CUSTOM_REAL / (xixl*(etayl*gammazl-etazl*gammayl) &
                        - xiyl*(etaxl*gammazl-etazl*gammaxl) &
                        + xizl*(etaxl*gammayl-etayl*gammaxl))

          duxdxl = xixl*tempx1l + etaxl*tempx2l + gammaxl*tempx3l
          duxdyl = xiyl*tempx1l + etayl*tempx2l + gammayl*tempx3l
          duxdzl = xizl*tempx1l + etazl*tempx2l + gammazl*tempx3l

          duydxl = xixl*tempy1l + etaxl*tempy2l + gammaxl*tempy3l
          duydyl = xiyl*tempy1l + etayl*tempy2l + gammayl*tempy3l
          duydzl = xizl*tempy1l + etazl*tempy2l + gammazl*tempy3l

          duzdxl = xixl*tempz1l + etaxl*tempz2l + gammaxl*tempz3l
          duzdyl = xiyl*tempz1l + etayl*tempz2l + gammayl*tempz3l
          duzdzl = xizl*tempz1l + etazl*tempz2l + gammazl*tempz3l


          rotations_elem(1,i,j,k)= 0.5 *(duzdyl - duydzl) !x
          rotations_elem(2,i,j,k)= 0.5 *(duxdzl - duzdxl) !y
          rotations_elem(3,i,j,k)= 0.5 *(duydxl - duxdyl) !z

        enddo
      enddo
    enddo


!! now different values for gradients in vertical direction (k=NGLLZ)
!
!    k=NGLLZ
!      do j=1,NGLLY
!        do i=1,NGLLX
!
!          tempx1l = 0._CUSTOM_REAL
!          tempx2l = 0._CUSTOM_REAL
!          tempx3l = 0._CUSTOM_REAL
!
!          tempy1l = 0._CUSTOM_REAL
!          tempy2l = 0._CUSTOM_REAL
!          tempy3l = 0._CUSTOM_REAL
!
!          tempz1l = 0._CUSTOM_REAL
!          tempz2l = 0._CUSTOM_REAL
!          tempz3l = 0._CUSTOM_REAL
!
!
!!SOPTION UNROLL(5)
!          do l=1,NGLLX
!            hp1 = hprime_xx(i,l)
!            iglob = ibool(l,j,k,ispec)
!            tempx1l = tempx1l + displ(1,iglob)*hp1
!            tempy1l = tempy1l + displ(2,iglob)*hp1
!            tempz1l = tempz1l + displ(3,iglob)*hp1
!!!! can merge these loops because NGLLX = NGLLY = NGLLZ          enddo
!
!!SOPTION UNROLL(5)
!!!! can merge these loops because NGLLX = NGLLY = NGLLZ          do l=1,NGLLY
!            hp2 = hprime_yy(j,l)
!            iglob = ibool(i,l,k,ispec)
!            tempx2l = tempx2l + displ(1,iglob)*hp2
!            tempy2l = tempy2l + displ(2,iglob)*hp2
!            tempz2l = tempz2l + displ(3,iglob)*hp2
!!!! can merge these loops because NGLLX = NGLLY = NGLLZ          enddo
!
!!SOPTION UNROLL(5)
!!!! can merge these loops because NGLLX = NGLLY = NGLLZ          do l=1,NGLLZ
!            hp3 = hprime_zz(k,l)
!            iglob = ibool(i,j,l,ispec)
!            tempx3l = tempx3l + displ(1,iglob)*hp3
!            tempy3l = tempy3l + displ(2,iglob)*hp3
!            tempz3l = tempz3l + displ(3,iglob)*hp3
!          enddo
!
!!         get derivatives of ux, uy and uz with respect to x, y and z
!
!          xixl = xix(i,j,k,ispec)
!          xiyl = xiy(i,j,k,ispec)
!          xizl = xiz(i,j,k,ispec)
!          etaxl = etax(i,j,k,ispec)
!          etayl = etay(i,j,k,ispec)
!          etazl = etaz(i,j,k,ispec)
!          gammaxl = gammax(i,j,k,ispec)
!          gammayl = gammay(i,j,k,ispec)
!          gammazl = gammaz(i,j,k,ispec)
!          !jacobianl = jacobian(i,j,k,ispec)          ! LMU BS BS old version
!
!! compute the jacobian
!          jacobianl = 1._CUSTOM_REAL / (xixl*(etayl*gammazl-etazl*gammayl) &
!                        - xiyl*(etaxl*gammazl-etazl*gammaxl) &
!                        + xizl*(etaxl*gammayl-etayl*gammaxl))
!
!          duxdxl = xixl*tempx1l + etaxl*tempx2l + gammaxl*tempx3l
!          duxdyl = xiyl*tempx1l + etayl*tempx2l + gammayl*tempx3l
!          duxdzl = xizl*tempx1l + etazl*tempx2l + gammazl*tempx3l
!
!          duydxl = xixl*tempy1l + etaxl*tempy2l + gammaxl*tempy3l
!          duydyl = xiyl*tempy1l + etayl*tempy2l + gammayl*tempy3l
!          duydzl = xizl*tempy1l + etazl*tempy2l + gammazl*tempy3l
!
!          duzdxl = xixl*tempz1l + etaxl*tempz2l + gammaxl*tempz3l
!          duzdyl = xiyl*tempz1l + etayl*tempz2l + gammayl*tempz3l
!          duzdzl = xizl*tempz1l + etazl*tempz2l + gammazl*tempz3l
!
!
!          !rotations_elem(1,i,j,k)=  2. *(duzdyl) !x
!          !rotations_elem(2,i,j,k)= -2. *(duzdxl) !y
!          !rotations_elem(3,i,j,k)= 0.5 *(duydxl - duxdyl) !z
!
!! LMU BS BS changed formula, above is incorrect!
!          rotations_elem(1,i,j,k)=  1. *(duzdyl) !x
!          rotations_elem(2,i,j,k)= -1. *(duzdxl) !y
!          rotations_elem(3,i,j,k)= 0.5 *(duydxl - duxdyl) !z
!
!        enddo
!      enddo


  end subroutine get_curl

