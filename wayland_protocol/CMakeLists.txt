cmake_minimum_required(VERSION 3.20)
project(wayland-protocols NONE)

set(WL_PROTO_VERSION "1.50" CACHE STRING "wayland-protocols version")

set(PC_DIR "${CMAKE_CURRENT_BINARY_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")

set(PC_FILE "${PC_DIR}/wayland-protocols.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
datarootdir=\${prefix}/share
pkgdatadir=\${datarootdir}/wayland-protocols

Name: Wayland Protocols
Description: Wayland protocol files
Version: ${WL_PROTO_VERSION}
")

foreach(proto_dir IN ITEMS stable staging unstable)
    if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/${proto_dir}")
        install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/${proto_dir}/"
            DESTINATION "share/wayland-protocols/${proto_dir}"
            FILES_MATCHING PATTERN "*.xml"
        )
    endif()
endforeach()

install(FILES "${PC_FILE}"
    DESTINATION "libdata/pkgconfig"
)
