# CMake layer for libdrm 2.4.134 (core library only)
# Upstream ships Meson only; this file replaces meson.build for the core
# libdrm target. Lives OUTSIDE the upstream tree.
#
# Mirrors: meson.build of libdrm-2.4.134 (project, config.h, libdrm library,
#          header install, pkg-config, core-symbols check).
# Optional: amdgpu/ (LIBDRM_AMDGPU, default ON).
# Not covered yet: intel/ nouveau/ radeon/ omap/ exynos/ freedreno/
#          tegra/ vc4/ etnaviv/ man/ data/ tests/  (all off in our build).
#
# Status: UNVERIFIED on FreeBSD - written from upstream meson.build, not run.

cmake_minimum_required(VERSION 3.20)
project(libdrm VERSION 2.4.134 LANGUAGES C)

set(LIBDRM_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../third_party/libdrm"
    CACHE PATH "Pristine upstream libdrm source tree")
option(BUILD_SHARED_LIBS "Build libdrm as a shared library" ON)
option(LIBDRM_UDEV "meson option 'udev'" OFF)
option(LIBDRM_AMDGPU "Build libdrm_amdgpu (meson option 'amdgpu')" ON)
option(LIBDRM_SYMBOL_CHECK "Run exported-symbol check (symcheck.sh) as a ctest" ON)

get_filename_component(LIBDRM_SRC_DIR "${LIBDRM_SRC_DIR}" ABSOLUTE)

# ---- guard: source tree must be the version this layer was written for ----
if(NOT EXISTS "${LIBDRM_SRC_DIR}/xf86drm.c")
  message(FATAL_ERROR "LIBDRM_SRC_DIR=${LIBDRM_SRC_DIR} has no xf86drm.c")
endif()
file(READ "${LIBDRM_SRC_DIR}/meson.build" _mb)
string(REGEX MATCH "version : '([0-9]+\\.[0-9]+\\.[0-9]+)'" _m "${_mb}")
if(NOT CMAKE_MATCH_1 STREQUAL PROJECT_VERSION)
  message(FATAL_ERROR
    "Upstream is '${CMAKE_MATCH_1}', this layer is for '${PROJECT_VERSION}'. "
    "Re-diff against upstream meson.build before bumping.")
endif()

include(CheckCSourceCompiles)
include(CheckSymbolExists)
include(CheckIncludeFile)
include(CheckCCompilerFlag)
include(GNUInstallDirs)

set(CMAKE_REQUIRED_DEFINITIONS -D_GNU_SOURCE)
set(_GNU_SOURCE 1)

# ---- config.h inputs (names match upstream meson.build) ----
set(UDEV ${LIBDRM_UDEV})

check_symbol_exists(secure_getenv stdlib.h HAVE_SECURE_GETENV)
check_symbol_exists(open_memstream stdio.h HAVE_OPEN_MEMSTREAM)

check_c_source_compiles("
int atomic_add(int *i) { return __sync_add_and_fetch (i, 1); }
int atomic_cmpxchg(int *i, int j, int k) { return __sync_val_compare_and_swap (i, j, k); }
int main(void) { return 0; }" HAVE_LIBDRM_ATOMIC_PRIMITIVES)
set(HAVE_LIB_ATOMIC_OPS 0)   # libatomic_ops not used

if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
  set(HAVE_SYS_SYSCTL_H 0)
else()
  # FreeBSD needs sys/types.h before sys/sysctl.h
  check_c_source_compiles("
#include <sys/types.h>
#include <sys/sysctl.h>
int main(void) { return 0; }" HAVE_SYS_SYSCTL_H)
endif()

check_include_file(sys/select.h HAVE_SYS_SELECT_H)
check_include_file(alloca.h HAVE_ALLOCA_H)

check_c_source_compiles("
#include <sys/sysmacros.h>
int main(void) { return (int)(major(0) + minor(0) + makedev(0,0)); }"
  MAJOR_IN_SYSMACROS)
check_c_source_compiles("
#include <sys/mkdev.h>
int main(void) { return (int)(major(0) + minor(0) + makedev(0,0)); }"
  MAJOR_IN_MKDEV)

check_c_source_compiles("
__attribute__((visibility(\"hidden\"))) int f(void) { return 0; }
int main(void) { return f(); }" HAVE_VISIBILITY)

if(CMAKE_C_BYTE_ORDER STREQUAL "BIG_ENDIAN")
  set(HAVE_BIG_ENDIAN 1)
endif()

# Optional GPU backends and extras: all off in our build
foreach(_o EXYNOS FREEDRENO_KGSL INTEL NOUVEAU RADEON VC4 VMWGFX CAIRO VALGRIND)
  set(HAVE_${_o} 0)
endforeach()

configure_file("${CMAKE_CURRENT_SOURCE_DIR}/config.h.in"
               "${CMAKE_CURRENT_BINARY_DIR}/config.h")

# ---- clock_gettime: libc or -lrt ----
check_symbol_exists(clock_gettime time.h HAVE_CLOCK_GETTIME)
set(LIBDRM_LINK_LIBS "")
if(NOT HAVE_CLOCK_GETTIME)
  find_library(RT_LIB rt REQUIRED)
  list(APPEND LIBDRM_LINK_LIBS ${RT_LIB})
endif()

# ---- warning flags (same list as upstream, filtered by support) ----
set(LIBDRM_C_FLAGS "")
foreach(_f -Wsign-compare -Werror=undef -Werror=implicit-function-declaration
           -Wpointer-arith -Wwrite-strings -Wstrict-prototypes
           -Wmissing-prototypes -Wmissing-declarations -Wnested-externs
           -Wpacked -Wswitch-enum -Wmissing-format-attribute
           -Wstrict-aliasing=2 -Winit-self -Winline -Wshadow
           -Wdeclaration-after-statement -Wold-style-definition
           -Wno-unused-parameter -Wno-attributes -Wno-long-long
           -Wno-missing-field-initializers)
  string(MAKE_C_IDENTIFIER "LIBDRM_FLAG${_f}" _v)
  check_c_compiler_flag(${_f} ${_v})
  if(${_v})
    list(APPEND LIBDRM_C_FLAGS ${_f})
  endif()
endforeach()

# ---- generated fourcc table: our own C tool, no Python ----
# For cross builds pass a host-built tool: -DLIBDRM_FOURCC_TOOL=/path/gen_table_fourcc
set(LIBDRM_FOURCC_TOOL "" CACHE FILEPATH
    "Pre-built host gen_table_fourcc (empty = build it in-tree)")
if(LIBDRM_FOURCC_TOOL)
  set(_fourcc_exe "${LIBDRM_FOURCC_TOOL}")
  set(_fourcc_dep "${LIBDRM_FOURCC_TOOL}")
else()
  add_executable(gen_table_fourcc
    "${CMAKE_CURRENT_SOURCE_DIR}/gen_table_fourcc.c")
  set(_fourcc_exe gen_table_fourcc)
  set(_fourcc_dep gen_table_fourcc)
endif()
set(FOURCC_H "${CMAKE_CURRENT_BINARY_DIR}/generated_static_table_fourcc.h")
add_custom_command(
  OUTPUT "${FOURCC_H}"
  COMMAND ${_fourcc_exe}
          "${LIBDRM_SRC_DIR}/include/drm/drm_fourcc.h" "${FOURCC_H}"
  DEPENDS ${_fourcc_dep} "${LIBDRM_SRC_DIR}/include/drm/drm_fourcc.h"
  COMMENT "Generating generated_static_table_fourcc.h")

# ---- the library ----
add_library(drm
  "${LIBDRM_SRC_DIR}/xf86drm.c"
  "${LIBDRM_SRC_DIR}/xf86drmHash.c"
  "${LIBDRM_SRC_DIR}/xf86drmRandom.c"
  "${LIBDRM_SRC_DIR}/xf86drmSL.c"
  "${LIBDRM_SRC_DIR}/xf86drmMode.c"
  "${FOURCC_H}")

set_target_properties(drm PROPERTIES
  OUTPUT_NAME drm
  VERSION 2.${PROJECT_VERSION_PATCH}.0     # libdrm.so.2.134.0
  SOVERSION 2                              # libdrm.so.2
  C_STANDARD 11
  C_EXTENSIONS OFF
  C_VISIBILITY_PRESET hidden)

target_include_directories(drm PRIVATE
  "${CMAKE_CURRENT_BINARY_DIR}"            # config.h, generated header
  "${LIBDRM_SRC_DIR}"                      # meson implicit include dir
  "${LIBDRM_SRC_DIR}/include/drm")

target_compile_options(drm PRIVATE
  "SHELL:-include ${CMAKE_CURRENT_BINARY_DIR}/config.h"
  ${LIBDRM_C_FLAGS})

target_link_libraries(drm PRIVATE ${LIBDRM_LINK_LIBS})

# ---- install ----
install(TARGETS drm
  LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
  ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
  RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})

install(FILES
  "${LIBDRM_SRC_DIR}/libsync.h"
  "${LIBDRM_SRC_DIR}/xf86drm.h"
  "${LIBDRM_SRC_DIR}/xf86drmMode.h"
  DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})

set(_drm_hdrs drm drm_fourcc drm_mode drm_sarea i915_drm mach64_drm mga_drm
  msm_drm nouveau_drm qxl_drm r128_drm radeon_drm amdgpu_drm savage_drm
  sis_drm tegra_drm vc4_drm via_drm virtgpu_drm)
set(_drm_files "")
foreach(_h ${_drm_hdrs})
  list(APPEND _drm_files "${LIBDRM_SRC_DIR}/include/drm/${_h}.h")
endforeach()
install(FILES ${_drm_files} DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/libdrm)

if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
  set(LIBDRM_PC_DIR libdata/pkgconfig)
else()
  set(LIBDRM_PC_DIR ${CMAKE_INSTALL_LIBDIR}/pkgconfig)
endif()
configure_file("${CMAKE_CURRENT_SOURCE_DIR}/libdrm.pc.in"
               "${CMAKE_CURRENT_BINARY_DIR}/libdrm.pc" @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/libdrm.pc"
        DESTINATION ${LIBDRM_PC_DIR})

# ---- core symbol check (same test upstream runs) ----
if(LIBDRM_SYMBOL_CHECK AND BUILD_SHARED_LIBS)
  find_program(NM_PROGRAM nm)
  find_program(SH_PROGRAM sh)
  if(NM_PROGRAM AND SH_PROGRAM)
    enable_testing()
    add_test(NAME core-symbols-check
      COMMAND "${SH_PROGRAM}" "${CMAKE_CURRENT_SOURCE_DIR}/symcheck.sh"
              "$<TARGET_FILE:drm>" "${LIBDRM_SRC_DIR}/core-symbols.txt"
              "${NM_PROGRAM}")
  endif()
endif()

# =====================================================================
# libdrm_amdgpu  (mirrors amdgpu/meson.build)
# Status: UNVERIFIED. Source list taken from the NetBSD-vendored amdgpu/
# directory (June 2026, includes amdgpu_userq.c); guarded below against the
# real upstream amdgpu/meson.build so a mismatch fails loudly.
# =====================================================================
if(LIBDRM_AMDGPU)
  if(NOT HAVE_LIBDRM_ATOMIC_PRIMITIVES)
    message(FATAL_ERROR "libdrm_amdgpu requires atomics (upstream rule)")
  endif()
  find_package(Threads REQUIRED)

  set(AMDGPU_SRCS
    amdgpu_asic_id.c amdgpu_bo.c amdgpu_cs.c amdgpu_device.c
    amdgpu_gpu_info.c amdgpu_userq.c amdgpu_vamgr.c amdgpu_vm.c
    handle_table.c)

  file(READ "${LIBDRM_SRC_DIR}/amdgpu/meson.build" _amb)
  foreach(_s ${AMDGPU_SRCS})
    if(NOT _amb MATCHES "'${_s}'")
      message(FATAL_ERROR
        "${_s} not listed in upstream amdgpu/meson.build - source list drifted")
    endif()
  endforeach()
  string(REGEX MATCHALL "'[A-Za-z_]+\\.c'" _listed "${_amb}")
  list(LENGTH _listed _n_listed)
  list(LENGTH AMDGPU_SRCS _n_ours)
  if(NOT _n_listed EQUAL _n_ours)
    message(FATAL_ERROR
      "upstream amdgpu/meson.build lists ${_n_listed} .c files, layer has ${_n_ours}")
  endif()

  set(AMDGPU_SRC_PATHS "")
  foreach(_s ${AMDGPU_SRCS})
    list(APPEND AMDGPU_SRC_PATHS "${LIBDRM_SRC_DIR}/amdgpu/${_s}")
  endforeach()

  add_library(drm_amdgpu ${AMDGPU_SRC_PATHS})
  set_target_properties(drm_amdgpu PROPERTIES
    OUTPUT_NAME drm_amdgpu
    VERSION 1.${PROJECT_VERSION_PATCH}.0     # libdrm_amdgpu.so.1.134.0
    SOVERSION 1
    C_STANDARD 11
    C_EXTENSIONS OFF)
  # amdgpu sources use drm_public / visibility macros themselves; upstream
  # does not pass gnu_symbol_visibility here, so no visibility preset.

  target_include_directories(drm_amdgpu PRIVATE
    "${CMAKE_CURRENT_BINARY_DIR}"
    "${LIBDRM_SRC_DIR}"
    "${LIBDRM_SRC_DIR}/include/drm"
    "${LIBDRM_SRC_DIR}/amdgpu")

  target_compile_options(drm_amdgpu PRIVATE
    "SHELL:-include ${CMAKE_CURRENT_BINARY_DIR}/config.h"
    ${LIBDRM_C_FLAGS})

  # Table of ASIC ids is looked up at this path at runtime
  target_compile_definitions(drm_amdgpu PRIVATE
    "AMDGPU_ASIC_ID_TABLE=\"${CMAKE_INSTALL_PREFIX}/${CMAKE_INSTALL_DATADIR}/libdrm/amdgpu.ids\"")

  target_link_libraries(drm_amdgpu PRIVATE drm Threads::Threads ${LIBDRM_LINK_LIBS})

  install(TARGETS drm_amdgpu
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
  install(FILES "${LIBDRM_SRC_DIR}/amdgpu/amdgpu.h"
          DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/libdrm)
  install(FILES "${LIBDRM_SRC_DIR}/data/amdgpu.ids"
          DESTINATION ${CMAKE_INSTALL_DATADIR}/libdrm)

  configure_file("${CMAKE_CURRENT_SOURCE_DIR}/libdrm_amdgpu.pc.in"
                 "${CMAKE_CURRENT_BINARY_DIR}/libdrm_amdgpu.pc" @ONLY)
  install(FILES "${CMAKE_CURRENT_BINARY_DIR}/libdrm_amdgpu.pc"
          DESTINATION ${LIBDRM_PC_DIR})

  if(LIBDRM_SYMBOL_CHECK AND BUILD_SHARED_LIBS AND NM_PROGRAM AND SH_PROGRAM)
    enable_testing()
    add_test(NAME amdgpu-symbols-check
      COMMAND "${SH_PROGRAM}" "${CMAKE_CURRENT_SOURCE_DIR}/symcheck.sh"
              "$<TARGET_FILE:drm_amdgpu>"
              "${LIBDRM_SRC_DIR}/amdgpu/amdgpu-symbols.txt"
              "${NM_PROGRAM}")
  endif()
endif()
