# CMakeLists.txt for Perl (upstream perl5) - place in the ROOT of the perl source tree.
#
# Perl's own build is a shell Configure + make; this file drives exactly that
# (no reimplementation), out-of-tree, with FreeBSD make only.
#
#   cd perl && mkdir build && cd build
#   cmake ..                          # default prefix /usr/local on FreeBSD
#   cmake --build .                   # Configure + make, staged (no root needed)
#   cmake --build . --target perl-test   # optional: perl's test suite
#   cmake --install .                 # as root: copies the stage into the prefix
#   cmake --build . --target uninstall   # as root: removes exactly what --install put there
#   cmake --build . --target clean    # removes obj/ stage/ stamps/
#
# Policy: generator "Unix Makefiles" only; on FreeBSD make must be /usr/bin/make.
# Status: full cycle tested on Linux with GNU make; UNVERIFIED on FreeBSD.

cmake_minimum_required(VERSION 3.20)
project(perl LANGUAGES C)

include(ProcessorCount)

set(PERL_NOEXTENSIONS "DB_File;GDBM_File;NDBM_File;ODBM_File" CACHE STRING
    "Extensions to skip (defaults keep third-party DBM libs from /usr/local out)")
set(PERL_CONFIGURE_EXTRA "" CACHE STRING "Extra Configure arguments, ;-separated")
set(PERL_JOBS "" CACHE STRING "make -j N; empty = number of cores")
option(PERL_THREADS "Build a threaded perl (-Dusethreads)" OFF)
option(PERL_INSTALL_MAN "Install man pages" OFF)
option(PERL_RUN_TESTS "Run 'make test' during the build, before staging" OFF)

set(PERL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# ---- policy and sanity ----
if(NOT CMAKE_GENERATOR STREQUAL "Unix Makefiles")
  message(FATAL_ERROR "Generator is '${CMAKE_GENERATOR}'; policy is 'Unix Makefiles' only.")
endif()
if(CMAKE_BINARY_DIR STREQUAL CMAKE_SOURCE_DIR)
  message(FATAL_ERROR "In-source build refused. Use: mkdir build && cd build && cmake ..")
endif()
foreach(_f Configure patchlevel.h Makefile.SH)
  if(NOT EXISTS "${CMAKE_SOURCE_DIR}/${_f}")
    message(FATAL_ERROR "${CMAKE_SOURCE_DIR} is not a perl source tree (no ${_f})")
  endif()
endforeach()
string(FIND "${PERL_PREFIX}/" "${CMAKE_SOURCE_DIR}/" _pos)
if(_pos EQUAL 0)
  message(FATAL_ERROR "Install prefix must not be inside the perl source tree")
endif()

if(CMAKE_HOST_SYSTEM_NAME STREQUAL "FreeBSD")
  find_program(PERL_MAKE NAMES make PATHS /usr/bin NO_DEFAULT_PATH REQUIRED)
  get_filename_component(_cm "${CMAKE_MAKE_PROGRAM}" REALPATH)
  get_filename_component(_pm "${PERL_MAKE}" REALPATH)
  if(NOT _cm STREQUAL _pm)
    message(FATAL_ERROR "CMAKE_MAKE_PROGRAM is '${CMAKE_MAKE_PROGRAM}'; policy is FreeBSD make. "
                        "Use: cmake -DCMAKE_MAKE_PROGRAM=${PERL_MAKE} ..")
  endif()
else()
  find_program(PERL_MAKE NAMES make REQUIRED)
  message(WARNING "Host is ${CMAKE_HOST_SYSTEM_NAME}: using ${PERL_MAKE}; FreeBSD-make policy not enforced.")
endif()

# ---- version (informational; odd minor = development release) ----
file(READ "${CMAKE_SOURCE_DIR}/patchlevel.h" _pl)
string(REGEX MATCH "#define[ \t]+PERL_REVISION[ \t]+([0-9]+)" _m "${_pl}")
set(_rev "${CMAKE_MATCH_1}")
string(REGEX MATCH "#define[ \t]+PERL_VERSION[ \t]+([0-9]+)" _m "${_pl}")
set(_ver "${CMAKE_MATCH_1}")
string(REGEX MATCH "#define[ \t]+PERL_SUBVERSION[ \t]+([0-9]+)" _m "${_pl}")
set(_sub "${CMAKE_MATCH_1}")

# ---- Configure arguments ----
set(_cfg -des -Dmksymlinks "-Dprefix=${PERL_PREFIX}" "-Dcc=${CMAKE_C_COMPILER}"
         -Uinstallusrbinperl)
if(_ver MATCHES "^[0-9]+$")
  math(EXPR _odd "${_ver} % 2")
  if(_odd EQUAL 1)
    list(APPEND _cfg -Dusedevel)
  endif()
endif()
list(APPEND _cfg $<IF:$<BOOL:${PERL_THREADS}>,-Dusethreads,-Uusethreads>)
if(NOT PERL_INSTALL_MAN)
  list(APPEND _cfg -Dman1dir=none -Dman3dir=none)
endif()
if(PERL_NOEXTENSIONS)
  string(REPLACE ";" " " _noext "${PERL_NOEXTENSIONS}")
  list(APPEND _cfg "-Dnoextensions=${_noext}")
endif()
list(APPEND _cfg ${PERL_CONFIGURE_EXTRA})

if(PERL_JOBS STREQUAL "")
  ProcessorCount(PERL_JOBS)
  if(PERL_JOBS EQUAL 0)
    set(PERL_JOBS 1)
  endif()
endif()

# ---- build pipeline: configure -> build -> (test) -> stage ----
set(OBJ    "${CMAKE_BINARY_DIR}/obj")
set(STAGE  "${CMAKE_BINARY_DIR}/stage")
set(STAMPS "${CMAKE_BINARY_DIR}/stamps")

add_custom_command(OUTPUT "${STAMPS}/configured"
  COMMAND ${CMAKE_COMMAND} -E rm -rf "${OBJ}" "${STAGE}"
  COMMAND ${CMAKE_COMMAND} -E make_directory "${OBJ}" "${STAMPS}"
  COMMAND ${CMAKE_COMMAND} -E chdir "${OBJ}" sh "${CMAKE_SOURCE_DIR}/Configure" ${_cfg}
  COMMAND ${CMAKE_COMMAND} -E touch "${STAMPS}/configured"
  DEPENDS "${CMAKE_CURRENT_LIST_FILE}"
  COMMENT "perl: Configure (out of tree, prefix ${PERL_PREFIX})"
  VERBATIM)

add_custom_command(OUTPUT "${STAMPS}/built"
  COMMAND ${CMAKE_COMMAND} -E chdir "${OBJ}" "${PERL_MAKE}" -j${PERL_JOBS}
  COMMAND ${CMAKE_COMMAND} -E touch "${STAMPS}/built"
  DEPENDS "${STAMPS}/configured"
  COMMENT "perl: make -j${PERL_JOBS}"
  VERBATIM)

set(_pre_stage "")
if(PERL_RUN_TESTS)
  set(_pre_stage COMMAND ${CMAKE_COMMAND} -E chdir "${OBJ}" "${PERL_MAKE}" test)
endif()
add_custom_command(OUTPUT "${STAMPS}/staged"
  ${_pre_stage}
  COMMAND ${CMAKE_COMMAND} -E rm -rf "${STAGE}"
  COMMAND ${CMAKE_COMMAND} -E chdir "${OBJ}" "${PERL_MAKE}" install "DESTDIR=${STAGE}"
  COMMAND ${CMAKE_COMMAND} -E touch "${STAMPS}/staged"
  DEPENDS "${STAMPS}/built"
  COMMENT "perl: staging install into ${STAGE}"
  VERBATIM)

add_custom_target(perl ALL DEPENDS "${STAMPS}/staged")

add_custom_target(perl-test
  COMMAND ${CMAKE_COMMAND} -E chdir "${OBJ}" "${PERL_MAKE}" test
  DEPENDS "${STAMPS}/built"
  COMMENT "perl: make test" VERBATIM)

# `cmake --build . --target clean` removes all build products
set_directory_properties(PROPERTIES ADDITIONAL_CLEAN_FILES "${OBJ};${STAGE};${STAMPS}")

# ---- install: copy the stage into the prefix (run as root for /usr/local) ----
# perl's DESTDIR install also drops stray man files at the stage root when man
# pages are disabled; only <stage><prefix> is installed, so they never leave the stage.
install(CODE "
  if(NOT CMAKE_INSTALL_PREFIX STREQUAL \"${PERL_PREFIX}\")
    message(FATAL_ERROR \"perl bakes its prefix in at configure time (${PERL_PREFIX}); \"
            \"reconfigure with -DCMAKE_INSTALL_PREFIX=... instead of --prefix\")
  endif()
  if(NOT IS_DIRECTORY \"${STAGE}${PERL_PREFIX}\")
    message(FATAL_ERROR \"nothing staged: run 'cmake --build .' first\")
  endif()
  if(EXISTS \"\$ENV{DESTDIR}${PERL_PREFIX}/bin/perl\")
    message(WARNING \"\$ENV{DESTDIR}${PERL_PREFIX}/bin/perl exists and will be overwritten\")
  endif()
")
install(DIRECTORY "${STAGE}${PERL_PREFIX}/" DESTINATION "${PERL_PREFIX}"
        USE_SOURCE_PERMISSIONS)

# ---- record what --install put down (CMake's own manifest omits DESTDIR) ----
file(WRITE "${CMAKE_BINARY_DIR}/record.cmake" [==[
file(GLOB_RECURSE _all LIST_DIRECTORIES true RELATIVE "${STAGE_ROOT}" "${STAGE_ROOT}/*")
set(_f "")
set(_d "")
foreach(_r IN LISTS _all)
  if(IS_DIRECTORY "${STAGE_ROOT}/${_r}" AND NOT IS_SYMLINK "${STAGE_ROOT}/${_r}")
    if(_r MATCHES "/")                       # never record top-level dirs (bin, lib, share, ...)
      string(APPEND _d "${DEST_ROOT}/${_r}\n")
    endif()
  else()
    string(APPEND _f "${DEST_ROOT}/${_r}\n")
  endif()
endforeach()
file(WRITE "${OUT}/install_files.txt" "${_f}")
file(WRITE "${OUT}/install_dirs.txt" "${_d}")
]==])
install(CODE "
  execute_process(COMMAND \"${CMAKE_COMMAND}\" \"-DSTAGE_ROOT=${STAGE}${PERL_PREFIX}\"
                  \"-DDEST_ROOT=\$ENV{DESTDIR}${PERL_PREFIX}\" \"-DOUT=${CMAKE_BINARY_DIR}\"
                  -P \"${CMAKE_BINARY_DIR}/record.cmake\" RESULT_VARIABLE _r)
  if(NOT _r EQUAL 0)
    message(FATAL_ERROR \"could not record the installed file list\")
  endif()
")

# ---- uninstall: removes exactly what --install recorded, then empty perl dirs ----
file(WRITE "${CMAKE_BINARY_DIR}/uninstall.cmake" [==[
if(NOT EXISTS "${OUT}/install_files.txt")
  message(FATAL_ERROR "No install record: was 'cmake --install .' run from this build directory?")
endif()
file(STRINGS "${OUT}/install_files.txt" _files)
set(_n 0)
foreach(_f IN LISTS _files)
  if(EXISTS "${_f}" OR IS_SYMLINK "${_f}")
    file(REMOVE "${_f}")
    math(EXPR _n "${_n} + 1")
  endif()
endforeach()
if(EXISTS "${OUT}/install_dirs.txt")
  file(STRINGS "${OUT}/install_dirs.txt" _dirs)
  list(SORT _dirs COMPARE STRING ORDER DESCENDING)   # children before parents
  foreach(_d IN LISTS _dirs)
    if(IS_DIRECTORY "${_d}")
      file(GLOB _kids LIST_DIRECTORIES true "${_d}/*")
      if(NOT _kids)
        file(REMOVE_RECURSE "${_d}")
      endif()
    endif()
  endforeach()
endif()
if(_n EQUAL 0)
  message(FATAL_ERROR "Nothing removed: none of the recorded files exist")
endif()
file(REMOVE "${OUT}/install_files.txt" "${OUT}/install_dirs.txt")
message(STATUS "Uninstalled ${_n} files; empty perl directories removed")
]==])
add_custom_target(uninstall
  COMMAND ${CMAKE_COMMAND} "-DOUT=${CMAKE_BINARY_DIR}" -P "${CMAKE_BINARY_DIR}/uninstall.cmake"
  COMMENT "perl: uninstall" VERBATIM)

message(STATUS "perl ${_rev}.${_ver}.${_sub}: prefix=${PERL_PREFIX} make=${PERL_MAKE} -j${PERL_JOBS}")
