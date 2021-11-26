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
	$E/xcheck_input \
	$(EMPTY_MACRO)

ifeq ($(MCM),yes)
SEM3D_OBJECTS = \
  $O/model_MCM_SEM3D.SEM3D.o \
  $O/assemble_MPI_SEM3D_1D3D.SEM3D.o \
  $O/check_input.SEM3D.o \
  $(EMPTY_MACRO)

else 
SEM3D_OBJECTS = \
  $O/check_input.SEM3D.o \
  $(EMPTY_MACRO)
endif

# These files come from the shared directory
SEM3D_MESHFEM3D_OBJECTS = \
	$O/meshfem3D_par.check_module.o \
	$(EMPTY_MACRO)

# These files come from the shared directory
SEM3D_SHARED_OBJECTS = \
	$O/shared_par.shared_module.o \
	$O/adios_manager.shared_adios_module.o \
	$O/auto_ner.shared.o \
	$O/binary_c_io.cc.o \
	$O/broadcast_computed_parameters.shared.o \
	$O/count_elements.shared.o \
	$O/count_number_of_sources.shared.o \
	$O/count_points.shared.o \
	$O/create_name_database.shared.o \
	$O/define_all_layers.shared.o \
	$O/euler_angles.shared.o \
	$O/exit_mpi.shared.o \
	$O/flush_system.shared.o \
	$O/get_all_eight_slices.shared.o \
	$O/get_global.shared.o \
	$O/get_model_parameters.shared.o \
	$O/get_timestep_and_layers.shared.o \
	$O/gll_library.shared.o \
	$O/heap_sort.shared.o \
	$O/hex_nodes.shared.o \
	$O/init_openmp.shared.o \
	$O/intgrl.shared.o \
	$O/lagrange_poly.shared.o \
	$O/make_ellipticity.shared.o \
	$O/memory_eval.shared.o \
	$O/model_prem.shared.o \
	$O/model_Sohl.shared.o \
	$O/model_topo_bathy.shared.o \
	$O/model_vpremoon.shared.o \
	$O/parallel.sharedmpi.o \
	$O/param_reader.cc.o \
	$O/read_compute_parameters.shared.o \
	$O/read_parameter_file.shared.o \
	$O/read_value_parameters.shared.o \
	$O/reduce.shared.o \
	$O/rthetaphi_xyz.shared.o \
	$O/save_header_file.shared.o \
	$O/smooth_weights_vec.shared.o \
	$O/sort_array_coordinates.shared.o \
	$O/spline_routines.shared.o \
	$O/write_VTK_file.shared.o \
	$O/ylm.shared.o \
	$(EMPTY_MACRO)

SEM3D_MODULES = \
	$(EMPTY_MACRO)

#ifeq ($(MCM),yes)
# For xcheck_input
meshfem3D_SEM3D_CI_OBJECTS += \
	$(SEM3D_SHARED_OBJECTS) \
	$(SEM3D_MESHFEM3D_OBJECTS) \
	$(SEM3D_OBJECTS) \
	$(EMPTY_MACRO)
#endif # BS BS MCM

#######################################

####
#### rules for executables
####

#ifeq ($(MCM),yes)
# BS BS MCM
${E}/xcheck_input: $(meshfem3D_SEM3D_CI_OBJECTS)
## use MPI here
	${MPIFCCOMPILE_CHECK} -o $@ $+ $(LDFLAGS) $(MPILIBS) $(LIBS)
#endif # BS BS MCM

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

