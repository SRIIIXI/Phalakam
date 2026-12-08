cmake_minimum_required(VERSION 3.20)
project(seatd C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(SEATD_VERSION_MAJOR 0)
set(SEATD_VERSION_MINOR 9)
set(SEATD_VERSION_MICRO 1)
set(SEATD_VERSION "${SEATD_VERSION_MAJOR}.${SEATD_VERSION_MINOR}.${SEATD_VERSION_MICRO}")
set(LIBSEAT_SO_VERSION 1)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(MAKE_DIRECTORY "${GEN_DIR}")

include(CheckIncludeFile)
include(CheckSymbolExists)

check_include_file("sys/socket.h" HAVE_SYS_SOCKET_H)
check_symbol_exists("getpeereid" "unistd.h" HAVE_GETPEEREID)
check_symbol_exists("getpeerucred" "ucred.h" HAVE_GETPEERUCRED)

add_compile_definitions(SEATD_ENABLED=1)

# Generated CMake / FreeBSD compatibility header
set(SEATD_COMPAT_H "${GEN_DIR}/seatd_cmake_config.h")
file(WRITE "${SEATD_COMPAT_H}"
"#pragma once

#ifdef unix
#undef unix
#endif

#ifndef SEATD_ENABLED
#define SEATD_ENABLED 1
#endif

#ifndef SEATD_DEFAULTPATH
#define SEATD_DEFAULTPATH \"/var/run/seatd.sock\"
#endif

#ifndef PATH_SEATD_SOCK
#define PATH_SEATD_SOCK SEATD_DEFAULTPATH
#endif

#define SEATD_VERSION \"${SEATD_VERSION}\"
#define SEATD_DEFAULT_SOCKET SEATD_DEFAULTPATH
")

if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    file(APPEND "${SEATD_COMPAT_H}"
"#define HAVE_FREEBSD 1
#include <sys/types.h>
#include <sys/param.h>
#include <sys/ucred.h>
")
endif()

if(HAVE_GETPEEREID)
    file(APPEND "${SEATD_COMPAT_H}" "#define HAVE_GETPEEREID 1\n")
endif()
if(HAVE_GETPEERUCRED)
    file(APPEND "${SEATD_COMPAT_H}" "#define HAVE_GETPEERUCRED 1\n")
endif()

configure_file("${SEATD_COMPAT_H}" "${GEN_DIR}/config.h" COPYONLY)

# Collect common helpers (connection, terminal, drm, hidraw, path, log, list, etc.)
file(GLOB SEATD_COMMON_SRCS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/common/*.c"
)
list(FILTER SEATD_COMMON_SRCS EXCLUDE REGEX ".*/test.*")

# 1. libseat shared library
set(LIBSEAT_SRCS
    "${CMAKE_CURRENT_SOURCE_DIR}/libseat/libseat.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/libseat/backend/seatd.c"
)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/libseat/backend/noop.c")
    list(APPEND LIBSEAT_SRCS "${CMAKE_CURRENT_SOURCE_DIR}/libseat/backend/noop.c")
endif()

add_library(seat SHARED
    ${LIBSEAT_SRCS}
    ${SEATD_COMMON_SRCS}
)
set_target_properties(seat PROPERTIES
    OUTPUT_NAME "seat"
    VERSION "${LIBSEAT_SO_VERSION}.0.0"
    SOVERSION "${LIBSEAT_SO_VERSION}"
)

target_compile_options(seat PRIVATE "-include" "${SEATD_COMPAT_H}")

target_include_directories(seat
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/libseat>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/common"
)

if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    target_link_libraries(seat PRIVATE util)
endif()

# 2. seatd daemon executable
file(GLOB SEATD_DAEMON_SRCS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/seatd/*.c"
)
list(FILTER SEATD_DAEMON_SRCS EXCLUDE REGEX ".*/test.*")

if(SEATD_DAEMON_SRCS)
    add_executable(seatd
        ${SEATD_DAEMON_SRCS}
        ${SEATD_COMMON_SRCS}
    )

    target_compile_definitions(seatd PRIVATE
        SEATD_ENABLED=1
        SEATD_DAEMON=1
    )

    target_compile_options(seatd PRIVATE "-include" "${SEATD_COMPAT_H}")

    target_include_directories(seatd PRIVATE
        "${GEN_DIR}"
        "${CMAKE_CURRENT_SOURCE_DIR}/include"
        "${CMAKE_CURRENT_SOURCE_DIR}/seatd"
        "${CMAKE_CURRENT_SOURCE_DIR}/common"
    )

    if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
        target_link_libraries(seatd PRIVATE util)
    endif()

    install(TARGETS seatd
        RUNTIME DESTINATION bin
    )
endif()

# Generate libseat.pc
set(PC_FILE "${GEN_DIR}/libseat.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: libseat
Description: Universal seat management library
Version: ${SEATD_VERSION}
Libs: -L\${libdir} -lseat
Cflags: -I\${includedir}
"
)

install(TARGETS seat
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
)

install(FILES
    "${CMAKE_CURRENT_SOURCE_DIR}/include/libseat.h"
    DESTINATION include
)

install(FILES "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
