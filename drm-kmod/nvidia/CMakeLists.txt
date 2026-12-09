cmake_minimum_required(VERSION 3.20)
project(drm_66_kmod_nvidia NONE)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    message(FATAL_ERROR "This CMake wrapper is intended for FreeBSD")
endif()

set(NVIDIA_DRM_SRC_DIR "/root/external/nvidia-drm" CACHE PATH "Path to nvidia-drm kernel module source directory")
set(DRM_KMOD_SRC_DIR "/root/external/drm-kmod" CACHE PATH "Path to drm-66-kmod source root (for DRM headers)")
set(BSD_SRC_TOP "/usr/src" CACHE PATH "Path to FreeBSD source tree")
set(KMOD_INSTALL_DIR "/boot/modules" CACHE PATH "Kernel module destination directory")

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/obj")

find_program(FREEBSD_MAKE make REQUIRED)

set(DRM_INC_FLAGS
    "-I${DRM_KMOD_SRC_DIR}/linuxkpi/dummy/include"
    "-I${DRM_KMOD_SRC_DIR}/linuxkpi/gpl/include"
    "-I${DRM_KMOD_SRC_DIR}/drivers/gpu/drm/include"
)

set(MAKE_ENV_ARGS
    "SYSDIR=${BSD_SRC_TOP}/sys"
    "KMODDIR=${KMOD_INSTALL_DIR}"
    "MAKEOBJDIRPREFIX=${CMAKE_CURRENT_BINARY_DIR}/obj"
    "CFLAGS=-D__FreeBSD_drm_kmod__=1 ${DRM_INC_FLAGS}"
)

add_custom_target(build_nvidia_drm ALL
    COMMAND ${CMAKE_COMMAND} -E env ${MAKE_ENV_ARGS}
        ${FREEBSD_MAKE} -C "${NVIDIA_DRM_SRC_DIR}" -j4
    WORKING_DIRECTORY "${NVIDIA_DRM_SRC_DIR}"
    COMMENT "Building FreeBSD nvidia-drm.ko against drm-66-kmod"
    VERBATIM
)

add_custom_target(install_nvidia_drm
    COMMAND ${CMAKE_COMMAND} -E env ${MAKE_ENV_ARGS}
        ${FREEBSD_MAKE} -C "${NVIDIA_DRM_SRC_DIR}" install
    DEPENDS build_nvidia_drm
    COMMENT "Installing nvidia-drm.ko to ${KMOD_INSTALL_DIR}"
    VERBATIM
)
