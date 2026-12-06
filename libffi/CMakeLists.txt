cmake_minimum_required(VERSION 3.20)
project(libffi_wrapper LANGUAGES C)

set(LIBFFI_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}" CACHE PATH "Path to libffi source directory")
set(LIBFFI_WORK_DIR "${CMAKE_CURRENT_BINARY_DIR}/src_build" CACHE PATH "Out-of-tree autotools build directory")
set(LIBFFI_CONFIGURE_ARGS "--disable-docs" CACHE STRING "Extra arguments passed to libffi configure")

if(NOT EXISTS "${LIBFFI_SRC_DIR}/configure")
    message(FATAL_ERROR "configure script not found in ${LIBFFI_SRC_DIR}")
endif()

file(MAKE_DIRECTORY "${LIBFFI_WORK_DIR}")

include(ProcessorCount)
ProcessorCount(NCPU)
if(NCPU EQUAL 0)
    set(NCPU 1)
endif()

set(LIBFFI_MAKE_JOBS "${NCPU}" CACHE STRING "Parallel jobs for libffi make")

set(LIBFFI_CONFIG_STAMP "${LIBFFI_WORK_DIR}/.configured")
set(LIBFFI_BUILD_STAMP "${LIBFFI_WORK_DIR}/.built")

# 1. Configure libffi
add_custom_command(
    OUTPUT "${LIBFFI_CONFIG_STAMP}"
    COMMAND /bin/sh -c "mkdir -p '${LIBFFI_WORK_DIR}' && cd '${LIBFFI_WORK_DIR}' && CC='${CMAKE_C_COMPILER}' CFLAGS='${CMAKE_C_FLAGS}' LDFLAGS='${CMAKE_EXE_LINKER_FLAGS}' '${LIBFFI_SRC_DIR}/configure' --prefix='${CMAKE_INSTALL_PREFIX}' ${LIBFFI_CONFIGURE_ARGS} && : > '${LIBFFI_CONFIG_STAMP}'"
    WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
    DEPENDS "${LIBFFI_SRC_DIR}/configure"
    COMMENT "Configuring libffi in ${LIBFFI_WORK_DIR}"
    VERBATIM
)

# 2. Build libffi
add_custom_command(
    OUTPUT "${LIBFFI_BUILD_STAMP}"
    COMMAND /bin/sh -c "mkdir -p '${LIBFFI_WORK_DIR}' && cd '${LIBFFI_WORK_DIR}' && make -j'${LIBFFI_MAKE_JOBS}' && : > '${LIBFFI_BUILD_STAMP}'"
    WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
    DEPENDS "${LIBFFI_CONFIG_STAMP}"
    COMMENT "Building libffi with ${LIBFFI_MAKE_JOBS} jobs"
    VERBATIM
)

add_custom_target(libffi_build ALL
    DEPENDS "${LIBFFI_BUILD_STAMP}"
)

# 3. Install libffi into CMAKE_INSTALL_PREFIX (e.g. /usr/local)
install(CODE "
    if(NOT EXISTS \"${LIBFFI_BUILD_STAMP}\")
        message(FATAL_ERROR \"libffi has not been built yet. Run make / cmake --build first.\")
    endif()
    execute_process(
        COMMAND make install
        WORKING_DIRECTORY \"${LIBFFI_WORK_DIR}\"
        RESULT_VARIABLE _ffi_install_res
    )
    if(NOT _ffi_install_res EQUAL 0)
        message(FATAL_ERROR \"libffi 'make install' failed with exit code \${_ffi_install_res}\")
    endif()
" COMPONENT Unspecified)

# 4. Clean out-of-tree autotools build directory
add_custom_target(clean_libffi
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${LIBFFI_WORK_DIR}"
    COMMENT "Removing libffi build directory ${LIBFFI_WORK_DIR}"
    VERBATIM
)
