cmake_minimum_required(VERSION 3.20)
project(drm_66_kmod_amd NONE)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    message(FATAL_ERROR "This CMake file is intended for FreeBSD")
endif()

set(DRM_KMOD_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}" CACHE PATH "Path to drm-kmod source root")
set(BSD_SRC_TOP "/usr/src" CACHE PATH "Path to FreeBSD source tree")
set(KMOD_INSTALL_DIR "/boot/modules" CACHE PATH "Kernel module destination directory")
set(MOD_SUBDIR "amd")

set(KMOD_OBJ_PREFIX "${CMAKE_CURRENT_BINARY_DIR}/kmod_obj")
file(MAKE_DIRECTORY "${KMOD_OBJ_PREFIX}")

find_program(FREEBSD_MAKE make REQUIRED)

add_custom_target(build_amdgpu ALL
    COMMAND ${CMAKE_COMMAND} -E env
        "SYSDIR=${BSD_SRC_TOP}/sys"
        "KMODDIR=${KMOD_INSTALL_DIR}"
        "MAKEOBJDIRPREFIX=${KMOD_OBJ_PREFIX}"
        ${FREEBSD_MAKE} -C "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}" -j4
    WORKING_DIRECTORY "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}"
    COMMENT "Building amdgpu module from ${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}"
    VERBATIM
)

add_custom_target(install_amdgpu
    COMMAND ${CMAKE_COMMAND} -E env
        "SYSDIR=${BSD_SRC_TOP}/sys"
        "KMODDIR=${KMOD_INSTALL_DIR}"
        "MAKEOBJDIRPREFIX=${KMOD_OBJ_PREFIX}"
        ${FREEBSD_MAKE} -C "${DRM_KMOD_SRC_DIR}/${MOD_SUBDIR}" install
    DEPENDS build_amdgpu
    COMMENT "Installing amdgpu module to ${KMOD_INSTALL_DIR}"
    VERBATIM
)
