cmake_minimum_required(VERSION 3.20)
project(drm_66_kmod_intel NONE)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    message(FATAL_ERROR "This CMake wrapper is intended for FreeBSD")
endif()

set(DRM_KMOD_SRC_DIR "/root/external/drm-kmod" CACHE PATH "Path to drm-kmod source root")
set(BSD_SRC_TOP "/usr/src" CACHE PATH "Path to FreeBSD source tree")
set(KMOD_INSTALL_DIR "/boot/modules" CACHE PATH "Kernel module destination directory")
set(MOD_SUBDIR "i915kms")

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/obj")

find_program(FREEBSD_MAKE make REQUIRED)

set(MAKE_ENV_ARGS
    "SYSDIR=${BSD_SRC_TOP}/sys"
    "KMODDIR=${KMOD_INSTALL_DIR}"
    "MAKEOBJDIRPREFIX=${CMAKE_CURRENT_BINARY_DIR}/obj"
)

add_custom_target(build_i915kms ALL
    COMMAND ${CMAKE_COMMAND} -E env ${MAKE_ENV_ARGS}
        ${FREEBSD_MAKE} -C "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}" -j4
    WORKING_DIRECTORY "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}"
    COMMENT "Building FreeBSD i915kms.ko from drm-66-kmod source"
    VERBATIM
)

add_custom_target(install_i915kms
    COMMAND ${CMAKE_COMMAND} -E env ${MAKE_ENV_ARGS}
        ${FREEBSD_MAKE} -C "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}" install
    DEPENDS build_i915kms
    COMMENT "Installing i915kms.ko to ${KMOD_INSTALL_DIR}"
    VERBATIM
)