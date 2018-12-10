#=====================================================================
#
#          S p e c f e m 3 D  G l o b e  V e r s i o n  7 . 0
#          --------------------------------------------------
#
#     Main historical authors: Dimitri Komatitsch and Jeroen Tromp
#                        Princeton University, USA
#                and CNRS / University of Marseille, France
#                 (there are currently many more authors!)
# (c) Princeton University and CNRS / University of Marseille, April 2014
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along
# with this program; if not, write to the Free Software Foundation, Inc.,
# 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
#
#=====================================================================

#######################################

SEM3D_TARGETS = \
	$(SEM3D_OBJECTS) \
	$(EMPTY_MACRO)

SEM3D_OBJECTS = \
  $O/model_MCM_SEM3D.SEM3D.o \
  $O/check_input.SEM3D.o \
  $(EMPTY_MACRO)

SEM3D_MODULES = \
	$(EMPTY_MACRO)

#######################################

## compilation directories
S := ${S_TOP}/src/SEM3D
$(SEM3D_OBJECTS): S = ${S_TOP}/src/SEM3D


####
#### rule for each .o file below
####

##
## SEM3D
##

$O/%.SEM3D_module.o: $S/mp.h $S/mcm.h $S/%.f90
	${FCCOMPILE_CHECK} ${FCFLAGS_f90} -c -o $@ $<

$O/%.SEM3D.o: $S/%.f90 
	${FCCOMPILE_CHECK} ${FCFLAGS_f90} -c -o $@ $<

$O/%.SEM3D.o: $S/%.F90 
	${FCCOMPILE_CHECK} ${FCFLAGS_f90} -c -o $@ $<

$O/%.SEM3Dmpi.o: $S/%.f90 
	${MPIFCCOMPILE_CHECK} ${FCFLAGS_f90} -c -o $@ $<

