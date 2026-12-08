cmake_minimum_required(VERSION 3.20)
project(pixman C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(PIXMAN_VERSION_MAJOR 0)
set(PIXMAN_VERSION_MINOR 46)
set(PIXMAN_VERSION_MICRO 4)
set(PIXMAN_VERSION "${PIXMAN_VERSION_MAJOR}.${PIXMAN_VERSION_MINOR}.${PIXMAN_VERSION_MICRO}")
set(PIXMAN_VERSION_STRING "\"${PIXMAN_VERSION}\"")

include(CheckIncludeFile)
include(CheckSymbolExists)
include(CheckCSourceCompiles)

check_include_file("sys/mman.h" HAVE_SYS_MMAN_H)
check_include_file("unistd.h" HAVE_UNISTD_H)
check_include_file("fenv.h" HAVE_FENV_H)
check_include_file("pthread.h" HAVE_PTHREAD_H)
check_symbol_exists("getpagesize" "unistd.h" HAVE_GETPAGESIZE)
check_symbol_exists("mmap" "sys/mman.h" HAVE_MMAP)
check_symbol_exists("mprotect" "sys/mman.h" HAVE_MPROTECT)
check_symbol_exists("posix_memalign" "stdlib.h" HAVE_POSIX_MEMALIGN)
check_symbol_exists("sigaction" "signal.h" HAVE_SIGACTION)
check_symbol_exists("alarm" "unistd.h" HAVE_ALARM)
check_symbol_exists("strtod" "stdlib.h" HAVE_STRTOD)
check_symbol_exists("fesetround" "fenv.h" HAVE_FESETROUND)

check_c_source_compiles("
#include <stdint.h>
int main(void) {
    volatile uint32_t x = 1;
    __sync_add_and_fetch(&x, 1);
    return (int)x;
}
" HAVE_GCC_ATOMIC_BUILTINS)

check_c_source_compiles("
static __thread int tls_var = 0;
int main(void) {
    tls_var = 42;
    return tls_var;
}
" HAVE_GNU_TLS)

check_c_source_compiles("
static _Thread_local int tls_var = 0;
int main(void) {
    tls_var = 42;
    return tls_var;
}
" HAVE_C11_TLS)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(MAKE_DIRECTORY "${GEN_DIR}")

set(PIXMAN_SUBDIR "${CMAKE_CURRENT_SOURCE_DIR}/pixman")

set(_CFG_CONTENT
"#pragma once
#define PACKAGE \"pixman\"
#define PACKAGE_VERSION \"${PIXMAN_VERSION}\"
#define PIXMAN_VERSION_STRING ${PIXMAN_VERSION_STRING}
#define PIXMAN_API
")

if(HAVE_SYS_MMAN_H)
    string(APPEND _CFG_CONTENT "#define HAVE_SYS_MMAN_H 1\n")
endif()
if(HAVE_UNISTD_H)
    string(APPEND _CFG_CONTENT "#define HAVE_UNISTD_H 1\n")
endif()
if(HAVE_FENV_H)
    string(APPEND _CFG_CONTENT "#define HAVE_FENV_H 1\n")
endif()
if(HAVE_PTHREAD_H)
    string(APPEND _CFG_CONTENT "#define HAVE_PTHREAD_H 1\n")
endif()
if(HAVE_GETPAGESIZE)
    string(APPEND _CFG_CONTENT "#define HAVE_GETPAGESIZE 1\n")
endif()
if(HAVE_MMAP)
    string(APPEND _CFG_CONTENT "#define HAVE_MMAP 1\n")
endif()
if(HAVE_MPROTECT)
    string(APPEND _CFG_CONTENT "#define HAVE_MPROTECT 1\n")
endif()
if(HAVE_POSIX_MEMALIGN)
    string(APPEND _CFG_CONTENT "#define HAVE_POSIX_MEMALIGN 1\n")
endif()
if(HAVE_SIGACTION)
    string(APPEND _CFG_CONTENT "#define HAVE_SIGACTION 1\n")
endif()
if(HAVE_ALARM)
    string(APPEND _CFG_CONTENT "#define HAVE_ALARM 1\n")
endif()
if(HAVE_STRTOD)
    string(APPEND _CFG_CONTENT "#define HAVE_STRTOD 1\n")
endif()
if(HAVE_FESETROUND)
    string(APPEND _CFG_CONTENT "#define HAVE_FESETROUND 1\n")
endif()
if(HAVE_GCC_ATOMIC_BUILTINS)
    string(APPEND _CFG_CONTENT "#define HAVE_GCC_ATOMIC_BUILTINS 1\n")
endif()

if(HAVE_GNU_TLS)
    string(APPEND _CFG_CONTENT "#define TLS __thread\n")
elseif(HAVE_C11_TLS)
    string(APPEND _CFG_CONTENT "#define TLS _Thread_local\n")
else()
    string(APPEND _CFG_CONTENT "#define PIXMAN_NO_TLS 1\n")
endif()

# Disable inline asm / SIMD blocks unless explicitly enabled; portable C fast paths remain active
string(APPEND _CFG_CONTENT "#define PIXMAN_NO_INLINE_ASM 1\n")

# Write pixman-config.h and config.h across expected include locations
file(WRITE "${GEN_DIR}/pixman-config.h" "${_CFG_CONTENT}")
file(WRITE "${CMAKE_CURRENT_SOURCE_DIR}/pixman-config.h" "${_CFG_CONTENT}")
file(WRITE "${PIXMAN_SUBDIR}/pixman-config.h" "${_CFG_CONTENT}")

file(WRITE "${GEN_DIR}/config.h" "${_CFG_CONTENT}")
file(WRITE "${CMAKE_CURRENT_SOURCE_DIR}/config.h" "${_CFG_CONTENT}")

# Generate pixman/pixman-version.h
set(PIXMAN_VER_GEN "${GEN_DIR}/pixman-version.h")
set(PIXMAN_VER_SRC "${PIXMAN_SUBDIR}/pixman-version.h")

if(EXISTS "${PIXMAN_SUBDIR}/pixman-version.h.in")
    file(READ "${PIXMAN_SUBDIR}/pixman-version.h.in" _VER_IN)
    string(REPLACE "@PIXMAN_VERSION_MAJOR@" "${PIXMAN_VERSION_MAJOR}" _VER_OUT "${_VER_IN}")
    string(REPLACE "@PIXMAN_VERSION_MINOR@" "${PIXMAN_VERSION_MINOR}" _VER_OUT "${_VER_OUT}")
    string(REPLACE "@PIXMAN_VERSION_MICRO@" "${PIXMAN_VERSION_MICRO}" _VER_OUT "${_VER_OUT}")
    file(WRITE "${PIXMAN_VER_GEN}" "${_VER_OUT}")
    file(WRITE "${PIXMAN_VER_SRC}" "${_VER_OUT}")
else()
    set(_VER_OUT
"#ifndef PIXMAN_VERSION_H
#define PIXMAN_VERSION_H

#define PIXMAN_VERSION_MAJOR ${PIXMAN_VERSION_MAJOR}
#define PIXMAN_VERSION_MINOR ${PIXMAN_VERSION_MINOR}
#define PIXMAN_VERSION_MICRO ${PIXMAN_VERSION_MICRO}

#define PIXMAN_VERSION_STRING \"${PIXMAN_VERSION}\"

#endif
")
    file(WRITE "${PIXMAN_VER_GEN}" "${_VER_OUT}")
    file(WRITE "${PIXMAN_VER_SRC}" "${_VER_OUT}")
endif()

# Core pixman C sources (excluding SIMD/assembly-specific backends and test/demo mains)
set(PIXMAN_CORE_SRCS
    "${PIXMAN_SUBDIR}/pixman.c"
    "${PIXMAN_SUBDIR}/pixman-access.c"
    "${PIXMAN_SUBDIR}/pixman-access-accessors.c"
    "${PIXMAN_SUBDIR}/pixman-bits-image.c"
    "${PIXMAN_SUBDIR}/pixman-combine32.c"
    "${PIXMAN_SUBDIR}/pixman-combine-float.c"
    "${PIXMAN_SUBDIR}/pixman-conical-gradient.c"
    "${PIXMAN_SUBDIR}/pixman-edge.c"
    "${PIXMAN_SUBDIR}/pixman-edge-accessors.c"
    "${PIXMAN_SUBDIR}/pixman-fast-path.c"
    "${PIXMAN_SUBDIR}/pixman-filter.c"
    "${PIXMAN_SUBDIR}/pixman-glyph.c"
    "${PIXMAN_SUBDIR}/pixman-gradient-walker.c"
    "${PIXMAN_SUBDIR}/pixman-image.c"
    "${PIXMAN_SUBDIR}/pixman-implementation.c"
    "${PIXMAN_SUBDIR}/pixman-linear-gradient.c"
    "${PIXMAN_SUBDIR}/pixman-matrix.c"
    "${PIXMAN_SUBDIR}/pixman-noop.c"
    "${PIXMAN_SUBDIR}/pixman-radial-gradient.c"
    "${PIXMAN_SUBDIR}/pixman-region16.c"
    "${PIXMAN_SUBDIR}/pixman-region32.c"
    "${PIXMAN_SUBDIR}/pixman-solid-fill.c"
    "${PIXMAN_SUBDIR}/pixman-timer.c"
    "${PIXMAN_SUBDIR}/pixman-trap.c"
    "${PIXMAN_SUBDIR}/pixman-utils.c"
)

if(EXISTS "${PIXMAN_SUBDIR}/pixman-glyph-cache.c")
    list(APPEND PIXMAN_CORE_SRCS "${PIXMAN_SUBDIR}/pixman-glyph-cache.c")
endif()

add_library(pixman-1 SHARED ${PIXMAN_CORE_SRCS})
set_target_properties(pixman-1 PROPERTIES
    OUTPUT_NAME "pixman-1"
    VERSION "0.46.4"
    SOVERSION "0"
    C_VISIBILITY_PRESET "default"
)

target_compile_definitions(pixman-1 PRIVATE HAVE_CONFIG_H)

target_include_directories(pixman-1
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<BUILD_INTERFACE:${PIXMAN_SUBDIR}>
        $<INSTALL_INTERFACE:include/pixman-1>
    PRIVATE
        "${PIXMAN_SUBDIR}"
)

find_package(Threads)
if(Threads_FOUND)
    target_link_libraries(pixman-1 PRIVATE Threads::Threads)
endif()
target_link_libraries(pixman-1 PRIVATE m)

# Generate pkg-config file pixman-1.pc
set(PC_DIR "${GEN_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")
set(PC_FILE "${PC_DIR}/pixman-1.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: Pixman
Description: Pixman library (portable C build)
Version: ${PIXMAN_VERSION}
Libs: -L\${libdir} -lpixman-1 -lm
Cflags: -I\${includedir}/pixman-1
"
)

install(TARGETS pixman-1
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

install(FILES
    "${PIXMAN_SUBDIR}/pixman.h"
    "${PIXMAN_VER_GEN}"
    DESTINATION include/pixman-1
)

install(FILES "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
