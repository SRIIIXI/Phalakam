cmake_minimum_required(VERSION 3.20)
project(wayland_wrapper LANGUAGES C)

set(WAYLAND_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}" CACHE PATH "Path to wayland source directory")
set(WAYLAND_WORK_DIR "${CMAKE_CURRENT_BINARY_DIR}/src_build" CACHE PATH "Out-of-tree build directory for wayland")
set(WAYLAND_MESON_ARGS "-Ddocumentation=false -Dtests=false" CACHE STRING "Extra arguments passed to meson setup for wayland")
set(WAYLAND_AUTOTOOLS_ARGS "--disable-documentation" CACHE STRING "Extra arguments passed to configure for wayland")

if(EXISTS "${WAYLAND_SRC_DIR}/meson.build")
    set(_WL_BUILD_MODE "MESON")
elseif(EXISTS "${WAYLAND_SRC_DIR}/configure")
    set(_WL_BUILD_MODE "AUTOTOOLS")
else()
    message(FATAL_ERROR "Neither meson.build nor configure found in ${WAYLAND_SRC_DIR}")
endif()

file(MAKE_DIRECTORY "${WAYLAND_WORK_DIR}")

include(ProcessorCount)
ProcessorCount(NCPU)
if(NCPU EQUAL 0)
    set(NCPU 1)
endif()

set(WAYLAND_JOBS "${NCPU}" CACHE STRING "Parallel build jobs for wayland")

set(WAYLAND_CONFIG_STAMP "${WAYLAND_WORK_DIR}/.configured")
set(WAYLAND_BUILD_STAMP "${WAYLAND_WORK_DIR}/.built")

if(_WL_BUILD_MODE STREQUAL "MESON")
    add_custom_command(
        OUTPUT "${WAYLAND_CONFIG_STAMP}"
        COMMAND /bin/sh -c "rm -rf '${WAYLAND_WORK_DIR}' && CC='${CMAKE_C_COMPILER}' CFLAGS='${CMAKE_C_FLAGS}' LDFLAGS='${CMAKE_EXE_LINKER_FLAGS}' meson setup '${WAYLAND_WORK_DIR}' '${WAYLAND_SRC_DIR}' --prefix='${CMAKE_INSTALL_PREFIX}' --buildtype=release ${WAYLAND_MESON_ARGS} && : > '${WAYLAND_CONFIG_STAMP}'"
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        DEPENDS "${WAYLAND_SRC_DIR}/meson.build"
        COMMENT "Configuring wayland via Meson in ${WAYLAND_WORK_DIR}"
        VERBATIM
    )

    add_custom_command(
        OUTPUT "${WAYLAND_BUILD_STAMP}"
        COMMAND /bin/sh -c "ninja -C '${WAYLAND_WORK_DIR}' -j'${WAYLAND_JOBS}' && : > '${WAYLAND_BUILD_STAMP}'"
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        DEPENDS "${WAYLAND_CONFIG_STAMP}"
        COMMENT "Building wayland with ${WAYLAND_JOBS} ninja jobs"
        VERBATIM
    )

    set(_WL_INSTALL_CMD "ninja -C '${WAYLAND_WORK_DIR}' install")
else()
    add_custom_command(
        OUTPUT "${WAYLAND_CONFIG_STAMP}"
        COMMAND /bin/sh -c "mkdir -p '${WAYLAND_WORK_DIR}' && cd '${WAYLAND_WORK_DIR}' && CC='${CMAKE_C_COMPILER}' CFLAGS='${CMAKE_C_FLAGS}' LDFLAGS='${CMAKE_EXE_LINKER_FLAGS}' '${WAYLAND_SRC_DIR}/configure' --prefix='${CMAKE_INSTALL_PREFIX}' ${WAYLAND_AUTOTOOLS_ARGS} && : > '${WAYLAND_CONFIG_STAMP}'"
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        DEPENDS "${WAYLAND_SRC_DIR}/configure"
        COMMENT "Configuring wayland via Autotools in ${WAYLAND_WORK_DIR}"
        VERBATIM
    )

    add_custom_command(
        OUTPUT "${WAYLAND_BUILD_STAMP}"
        COMMAND /bin/sh -c "mkdir -p '${WAYLAND_WORK_DIR}' && cd '${WAYLAND_WORK_DIR}' && make -j'${WAYLAND_JOBS}' && : > '${WAYLAND_BUILD_STAMP}'"
        WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        DEPENDS "${WAYLAND_CONFIG_STAMP}"
        COMMENT "Building wayland with ${WAYLAND_JOBS} make jobs"
        VERBATIM
    )

    set(_WL_INSTALL_CMD "make -C '${WAYLAND_WORK_DIR}' install")
endif()

add_custom_target(wayland_build ALL
    DEPENDS "${WAYLAND_BUILD_STAMP}"
)

install(CODE "
    if(NOT EXISTS \"${WAYLAND_BUILD_STAMP}\")
        message(FATAL_ERROR \"wayland has not been built yet. Run make / cmake --build first.\")
    endif()
    execute_process(
        COMMAND /bin/sh -c \"${_WL_INSTALL_CMD}\"
        RESULT_VARIABLE _wl_install_res
    )
    if(NOT _wl_install_res EQUAL 0)
        message(FATAL_ERROR \"wayland install failed with exit code \${_wl_install_res}\")
    endif()
" COMPONENT Unspecified)

add_custom_target(clean_wayland
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${WAYLAND_WORK_DIR}"
    COMMENT "Removing wayland build directory ${WAYLAND_WORK_DIR}"
    VERBATIM
)
