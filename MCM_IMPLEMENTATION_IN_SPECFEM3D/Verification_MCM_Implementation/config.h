/* config.h.  Generated from config.h.in by configure.  */
/* config.h.in.  Generated from configure.ac by autoheader.  */

/* Define to dummy `main' function (if any) required to link to the Fortran
   libraries. */
/* #undef FC_DUMMY_MAIN */

/* Define if F77 and FC dummy `main' functions are identical. */
/* #undef FC_DUMMY_MAIN_EQ_F77 */

/* Define to a macro mangling the given C identifier (in lower and upper
   case), which must not contain underscores, for linking with Fortran. */
#define FC_FUNC(name,NAME) name ## _

/* As FC_FUNC, but for C identifiers containing underscores. */
#define FC_FUNC_(name,NAME) name ## _

/* Define to the address where bug reports for this package should be sent. */
#define PACKAGE_BUGREPORT "jtromp AT princeton.edu"

/* Define to the full name of this package. */
#define PACKAGE_NAME "Specfem3D Globe"

/* Define to the full name and version of this package. */
#define PACKAGE_STRING "Specfem3D Globe 5.0.1"

/* Define to the one symbol short name of this package. */
#define PACKAGE_TARNAME "Specfem3DGlobe"

/* Define to the version of this package. */
#define PACKAGE_VERSION "5.0.1"

/* Uncomment to select optimized file i/o for regional simulations */
/* #define USE_MAP_FUNCTION  */
