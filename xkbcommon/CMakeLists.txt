cmake_minimum_required(VERSION 3.20)
project(xkbcommon C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(XKBCOMMON_VERSION_MAJOR 1)
set(XKBCOMMON_VERSION_MINOR 13)
set(XKBCOMMON_VERSION_MICRO 2)
set(XKBCOMMON_VERSION "${XKBCOMMON_VERSION_MAJOR}.${XKBCOMMON_VERSION_MINOR}.${XKBCOMMON_VERSION_MICRO}")

include(CheckIncludeFile)
include(CheckSymbolExists)
include(CheckFunctionExists)

check_include_file("unistd.h" HAVE_UNISTD_H)
check_include_file("fcntl.h" HAVE_FCNTL_H)
check_include_file("locale.h" HAVE_LOCALE_H)
check_include_file("xlocale.h" HAVE_XLOCALE_H)
check_function_exists("secure_getenv" HAVE_SECURE_GETENV)
check_function_exists("issetugid" HAVE_ISSETUGID)
check_function_exists("strndup" HAVE_STRNDUP)
check_function_exists("vasprintf" HAVE_VASPRINTF)
check_function_exists("newlocale" HAVE_NEWLOCALE)
check_function_exists("eaccess" HAVE_EACCESS)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(MAKE_DIRECTORY "${GEN_DIR}")

set(CONFIG_H_GEN "${GEN_DIR}/config.h")
set(CONFIG_H_SRC "${CMAKE_CURRENT_SOURCE_DIR}/config.h")

set(_CFG_CONTENT
"#pragma once
#define _GNU_SOURCE 1
#define PACKAGE \"libxkbcommon\"
#define PACKAGE_VERSION \"${XKBCOMMON_VERSION}\"
#define XKB_CONFIG_ROOT \"/usr/local/share/X11/xkb\"
#define XKB_CONFIG_EXTRA_PATH \"/etc/xkb\"
#define XLOCALEDIR \"/usr/local/share/X11/locale\"
#define DFLT_XKB_RULES \"evdev\"
#define DFLT_XKB_MODEL \"pc105\"
#define DFLT_XKB_LAYOUT \"us\"
#define DFLT_XKB_VARIANT \"\"
#define DFLT_XKB_OPTIONS \"\"
")

if(HAVE_UNISTD_H)
    string(APPEND _CFG_CONTENT "#define HAVE_UNISTD_H 1\n")
endif()
if(HAVE_FCNTL_H)
    string(APPEND _CFG_CONTENT "#define HAVE_FCNTL_H 1\n")
endif()
if(HAVE_LOCALE_H)
    string(APPEND _CFG_CONTENT "#define HAVE_LOCALE_H 1\n")
endif()
if(HAVE_XLOCALE_H)
    string(APPEND _CFG_CONTENT "#define HAVE_XLOCALE_H 1\n")
endif()
if(HAVE_SECURE_GETENV)
    string(APPEND _CFG_CONTENT "#define HAVE_SECURE_GETENV 1\n")
endif()
if(HAVE_ISSETUGID)
    string(APPEND _CFG_CONTENT "#define HAVE_ISSETUGID 1\n")
endif()
if(HAVE_STRNDUP)
    string(APPEND _CFG_CONTENT "#define HAVE_STRNDUP 1\n")
endif()
if(HAVE_VASPRINTF)
    string(APPEND _CFG_CONTENT "#define HAVE_VASPRINTF 1\n")
endif()
if(HAVE_NEWLOCALE)
    string(APPEND _CFG_CONTENT "#define HAVE_NEWLOCALE 1\n")
endif()
if(HAVE_EACCESS)
    string(APPEND _CFG_CONTENT "#define HAVE_EACCESS 1\n")
endif()

file(WRITE "${CONFIG_H_GEN}" "${_CFG_CONTENT}")
file(WRITE "${CONFIG_H_SRC}" "${_CFG_CONTENT}")

# Collect core C sources under src/ excluding x11/wayland/registry optional modules if present
file(GLOB_RECURSE XKB_ALL_SRCS CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c")

set(XKB_SRCS "")
foreach(src_file IN LISTS XKB_ALL_SRCS)
    file(RELATIVE_PATH rel_path "${CMAKE_CURRENT_SOURCE_DIR}/src" "${src_file}")
    if(rel_path MATCHES "^(x11|wayland|registry)/")
        continue()
    endif()
    if(rel_path MATCHES "(x11|wayland|registry)")
        continue()
    endif()
    list(APPEND XKB_SRCS "${src_file}")
endforeach()

add_library(xkbcommon SHARED ${XKB_SRCS})
set_target_properties(xkbcommon PROPERTIES
    OUTPUT_NAME "xkbcommon"
    VERSION "0.80.0"
    SOVERSION "0"
    C_VISIBILITY_PRESET "default"
)

target_compile_definitions(xkbcommon PRIVATE HAVE_CONFIG_H)

target_include_directories(xkbcommon
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
)

find_package(Threads)
if(Threads_FOUND)
    target_link_libraries(xkbcommon PRIVATE Threads::Threads)
endif()

# Generate xkbcommon.pc
set(PC_DIR "${GEN_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")
set(PC_FILE "${PC_DIR}/xkbcommon.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: xkbcommon
Description: XKB API common to servers and clients
Version: ${XKBCOMMON_VERSION}
Libs: -L\${libdir} -lxkbcommon
Cflags: -I\${includedir}
"
)

install(TARGETS xkbcommon
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/include/xkbcommon")
    install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/include/xkbcommon"
        DESTINATION include
        FILES_MATCHING PATTERN "*.h"
    )
endif()

install(FILES "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
