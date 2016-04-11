#######################################

include Makefile.inc # should be a copy of the latest Makefile in ../../SEM3D

#######################################

XVERIFY_OBJECTS = obj/meshfem3D_models.o obj/verify_model_MCM.o obj/exit_mpi.o $(LIBSPECFEM_MESHER)
xverify_model_MCM: $(XVERIFY_OBJECTS)
## use MPI here
	${MPIFCCOMPILE_CHECK} -o xverify_model_MCM $(XVERIFY_OBJECTS) $(MPILIBS)

obj/verify_model_MCM.o: constants.h verify_model_MCM.f90
	${MPIFCCOMPILE_CHECK} -c -o obj/verify_model_MCM.o ${FCFLAGS_f90} verify_model_MCM.f90

XVERIFY_SH_OBJECTS = obj/meshfem3D_models.o obj/verify_model_MCM_SH.o obj/exit_mpi.o $(LIBSPECFEM_MESHER)
xverify_model_MCM_SH: $(XVERIFY_SH_OBJECTS)
## use MPI here
	${MPIFCCOMPILE_CHECK} -o xverify_model_MCM_SH $(XVERIFY_SH_OBJECTS) $(MPILIBS)

obj/verify_model_MCM_SH.o: constants.h verify_model_MCM_SH.f90
	${MPIFCCOMPILE_CHECK} -c -o obj/verify_model_MCM_SH.o ${FCFLAGS_f90} verify_model_MCM_SH.f90

