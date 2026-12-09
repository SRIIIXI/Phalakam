cmake_minimum_required(VERSION 3.20)
project(drm_66_kmod_intel NONE)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    message(FATAL_ERROR "This CMake file is intended for FreeBSD")
endif()

set(DRM_KMOD_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}" CACHE PATH "Path to drm-kmod source root")
set(BSD_SRC_TOP "/usr/src" CACHE PATH "Path to FreeBSD source tree")
set(KMOD_INSTALL_DIR "/boot/modules" CACHE PATH "Kernel module destination directory")
set(MOD_SUBDIR "i915")

find_program(FREEBSD_MAKE make REQUIRED)

add_custom_target(build_i915kms ALL
    COMMAND ${CMAKE_COMMAND} -E env
        "SYSDIR=${BSD_SRC_TOP}/sys"
        "KMODDIR=${KMOD_INSTALL_DIR}"
        ${FREEBSD_MAKE} -C "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}" -j4
    WORKING_DIRECTORY "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}"
    COMMENT "Building i915kms module from ${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}"
    VERBATIM
)

add_custom_target(install_i915kms
    COMMAND ${CMAKE_COMMAND} -E env
        "SYSDIR=${BSD_SRC_TOP}/sys"
        "KMODDIR=${KMOD_INSTALL_DIR}"
        ${FREEBSD_MAKE} -C "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}" install
    DEPENDS build_i915kms
    COMMENT "Installing i915kms module to ${KMOD_INSTALL_DIR}"
    VERBATIM
)
