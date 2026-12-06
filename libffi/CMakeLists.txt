cmake_minimum_required(VERSION 3.20)
project(libffi_wrapper LANGUAGES C)

set(LIBFFI_SRC_DIR "" CACHE PATH "Path to libffi source directory")
set(LIBFFI_WORK_DIR "${CMAKE_CURRENT_BINARY_DIR}/src_build" CACHE PATH "Out-of-tree autotools build directory for libffi")
set(LIBFFI_CONFIGURE_ARGS "--disable-docs" CACHE STRING "Extra arguments passed to libffi configure")

if(NOT LIBFFI_SRC_DIR)
    message(FATAL_ERROR "LIBFFI_SRC_DIR must be set to the libffi source directory.")
endif()

if(NOT EXISTS "${LIBFFI_SRC_DIR}/configure")
    message(FATAL_ERROR "configure script not found in ${LIBFFI_SRC_DIR}. Run autoregen.sh first if building from git.")
endif()

include(ProcessorCount)
ProcessorCount(NCPU)
if(NCPU EQUAL 0)
    set(NCPU 1)
endif()

set(LIBFFI_MAKE_JOBS "${NCPU}" CACHE STRING "Parallel jobs for libffi make")

# Resolve installation prefix (defaults to CMAKE_INSTALL_PREFIX)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX "${CMAKE_CURRENT_BINARY_DIR}/stage" CACHE PATH "Install prefix" FORCE)
endif()

set(LIBFFI_CONFIG_STAMP "${LIBFFI_WORK_DIR}/.configured")
set(LIBFFI_BUILD_STAMP "${LIBFFI_WORK_DIR}/.built")

# 1. Configure step
add_custom_command(
    OUTPUT "${LIBFFI_CONFIG_STAMP}"
    COMMAND "${CMAKE_COMMAND}" -E make_directory "${LIBFFI_WORK_DIR}"
    COMMAND "${CMAKE_COMMAND}" -E env
            "CC=${CMAKE_C_COMPILER}"
            "CFLAGS=${CMAKE_C_FLAGS}"
            "LDFLAGS=${CMAKE_EXE_LINKER_FLAGS}"
            "${LIBFFI_SRC_DIR}/configure"
            "--prefix=${CMAKE_INSTALL_PREFIX}"
            ${LIBFFI_CONFIGURE_ARGS}
    COMMAND "${CMAKE_COMMAND}" -E touch "${LIBFFI_CONFIG_STAMP}"
    WORKING_DIRECTORY "${LIBFFI_WORK_DIR}"
    DEPENDS "${LIBFFI_SRC_DIR}/configure"
    COMMENT "Configuring libffi in ${LIBFFI_WORK_DIR}"
    VERBATIM
)

# 2. Build step (included in default ALL target)
add_custom_command(
    OUTPUT "${LIBFFI_BUILD_STAMP}"
    COMMAND make -j"${LIBFFI_MAKE_JOBS}"
    COMMAND "${CMAKE_COMMAND}" -E touch "${LIBFFI_BUILD_STAMP}"
    WORKING_DIRECTORY "${LIBFFI_WORK_DIR}"
    DEPENDS "${LIBFFI_CONFIG_STAMP}"
    COMMENT "Building libffi with ${LIBFFI_MAKE_JOBS} jobs"
    VERBATIM
)

add_custom_target(libffi_build ALL
    DEPENDS "${LIBFFI_BUILD_STAMP}"
)

# 3. Install step (triggered by `cmake --install <build_dir>`)
install(CODE "
    if(NOT EXISTS \"${LIBFFI_BUILD_STAMP}\")
        message(FATAL_ERROR \"libffi has not been built yet. Run cmake --build first.\")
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

# Optional convenience target for `cmake --build <build_dir> --target install`
add_custom_target(libffi_install
    COMMAND "${CMAKE_COMMAND}" --install "${CMAKE_BINARY_DIR}"
    DEPENDS libffi_build
    COMMENT "Installing libffi to ${CMAKE_INSTALL_PREFIX}"
    VERBATIM
)

# 4. Clean step (`cmake --build <build_dir> --target clean_libffi` or `clean`)
add_custom_target(clean_libffi
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${LIBFFI_WORK_DIR}"
    COMMENT "Removing libffi out-of-tree build directory ${LIBFFI_WORK_DIR}"
    VERBATIM
)

add_custom_target(clean
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${LIBFFI_WORK_DIR}"
    COMMENT "Cleaning libffi build artifacts"
    VERBATIM
)