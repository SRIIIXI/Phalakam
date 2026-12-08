cmake_minimum_required(VERSION 3.20)
project(mtdev C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(MTDEV_VERSION_MAJOR 1)
set(MTDEV_VERSION_MINOR 1)
set(MTDEV_VERSION_MICRO 7)
set(MTDEV_VERSION "${MTDEV_VERSION_MAJOR}.${MTDEV_VERSION_MINOR}.${MTDEV_VERSION_MICRO}")

include(CheckIncludeFile)

check_include_file("linux/input.h" HAVE_LINUX_INPUT_H)
check_include_file("dev/evdev/input.h" HAVE_DEV_EVDEV_INPUT_H)
check_include_file("sys/ioctl.h" HAVE_SYS_IOCTL_H)
check_include_file("sys/types.h" HAVE_SYS_TYPES_H)
check_include_file("fcntl.h" HAVE_FCNTL_H)
check_include_file("unistd.h" HAVE_UNISTD_H)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
set(MTDEV_INC_GEN "${GEN_DIR}/mtdev")
file(MAKE_DIRECTORY "${GEN_DIR}")
file(MAKE_DIRECTORY "${MTDEV_INC_GEN}")

set(CONFIG_H_GEN "${GEN_DIR}/config.h")
set(CONFIG_H_SRC "${CMAKE_CURRENT_SOURCE_DIR}/config.h")

set(_CFG_CONTENT
"#pragma once
#define PACKAGE \"mtdev\"
#define PACKAGE_VERSION \"${MTDEV_VERSION}\"
")

if(HAVE_SYS_TYPES_H)
    string(APPEND _CFG_CONTENT "#define HAVE_SYS_TYPES_H 1\n")
endif()
if(HAVE_SYS_IOCTL_H)
    string(APPEND _CFG_CONTENT "#define HAVE_SYS_IOCTL_H 1\n")
endif()
if(HAVE_FCNTL_H)
    string(APPEND _CFG_CONTENT "#define HAVE_FCNTL_H 1\n")
endif()
if(HAVE_UNISTD_H)
    string(APPEND _CFG_CONTENT "#define HAVE_UNISTD_H 1\n")
endif()
if(HAVE_LINUX_INPUT_H)
    string(APPEND _CFG_CONTENT "#define HAVE_LINUX_INPUT_H 1\n")
endif()
if(HAVE_DEV_EVDEV_INPUT_H)
    string(APPEND _CFG_CONTENT "#define HAVE_DEV_EVDEV_INPUT_H 1\n")
endif()

if(NOT HAVE_LINUX_INPUT_H)
    set(SHIM_LINUX_DIR "${GEN_DIR}/linux")
    file(MAKE_DIRECTORY "${SHIM_LINUX_DIR}")

    if(HAVE_DEV_EVDEV_INPUT_H)
        file(WRITE "${SHIM_LINUX_DIR}/input.h"
"#pragma once
#include <sys/time.h>
#include <sys/types.h>
#include <sys/ioctl.h>
#include <dev/evdev/input.h>

#ifndef input_event_sec
#define input_event_sec time.tv_sec
#endif
#ifndef input_event_usec
#define input_event_usec time.tv_usec
#endif
")
    else()
        file(WRITE "${SHIM_LINUX_DIR}/input.h"
"#pragma once
#include <sys/time.h>
#include <sys/types.h>
#include <sys/ioctl.h>
#include <stdint.h>

#ifndef input_event_sec
#define input_event_sec time.tv_sec
#endif
#ifndef input_event_usec
#define input_event_usec time.tv_usec
#endif

#ifndef _IOC_READ
#define _IOC_READ IOC_OUT
#endif
#ifndef _IOC_WRITE
#define _IOC_WRITE IOC_IN
#endif
#ifndef _IOC
#define _IOC(dir, type, nr, size) (((dir) << 30) | ((type) << 8) | (nr) | ((size) << 16))
#endif

struct input_event {
    struct timeval time;
    uint16_t type;
    uint16_t code;
    int32_t value;
};

struct input_absinfo {
    int32_t value;
    int32_t minimum;
    int32_t maximum;
    int32_t fuzz;
    int32_t flat;
    int32_t resolution;
};

#ifndef EV_SYN
#define EV_SYN 0x00
#endif
#ifndef EV_ABS
#define EV_ABS 0x03
#endif
#ifndef SYN_REPORT
#define SYN_REPORT 0
#endif
#ifndef SYN_MT_REPORT
#define SYN_MT_REPORT 2
#endif

#ifndef ABS_X
#define ABS_X 0x00
#endif
#ifndef ABS_Y
#define ABS_Y 0x01
#endif
#ifndef ABS_PRESSURE
#define ABS_PRESSURE 0x18
#endif
#ifndef ABS_MT_SLOT
#define ABS_MT_SLOT 0x2f
#endif
#ifndef ABS_MT_TOUCH_MAJOR
#define ABS_MT_TOUCH_MAJOR 0x30
#endif
#ifndef ABS_MT_TOUCH_MINOR
#define ABS_MT_TOUCH_MINOR 0x31
#endif
#ifndef ABS_MT_WIDTH_MAJOR
#define ABS_MT_WIDTH_MAJOR 0x32
#endif
#ifndef ABS_MT_WIDTH_MINOR
#define ABS_MT_WIDTH_MINOR 0x33
#endif
#ifndef ABS_MT_ORIENTATION
#define ABS_MT_ORIENTATION 0x34
#endif
#ifndef ABS_MT_POSITION_X
#define ABS_MT_POSITION_X 0x35
#endif
#ifndef ABS_MT_POSITION_Y
#define ABS_MT_POSITION_Y 0x36
#endif
#ifndef ABS_MT_TOOL_TYPE
#define ABS_MT_TOOL_TYPE 0x37
#endif
#ifndef ABS_MT_BLOB_ID
#define ABS_MT_BLOB_ID 0x38
#endif
#ifndef ABS_MT_TRACKING_ID
#define ABS_MT_TRACKING_ID 0x39
#endif
#ifndef ABS_MT_PRESSURE
#define ABS_MT_PRESSURE 0x3a
#endif
#ifndef ABS_MT_DISTANCE
#define ABS_MT_DISTANCE 0x3b
#endif
#ifndef ABS_MAX
#define ABS_MAX 0x3f
#endif
#ifndef ABS_CNT
#define ABS_CNT (ABS_MAX + 1)
#endif

#ifndef MT_TOOL_FINGER
#define MT_TOOL_FINGER 0
#endif
#ifndef MT_TOOL_PEN
#define MT_TOOL_PEN 1
#endif
#ifndef MT_TOOL_PALM
#define MT_TOOL_PALM 2
#endif

#ifndef EVIOCGABS
#define EVIOCGABS(abs) _IOR('E', 0x40 + (abs), struct input_absinfo)
#endif
#ifndef EVIOCGBIT
#define EVIOCGBIT(ev, len) _IOC(_IOC_READ, 'E', 0x20 + (ev), (len))
#endif
")
    endif()
endif()

file(WRITE "${CONFIG_H_GEN}" "${_CFG_CONTENT}")
file(WRITE "${CONFIG_H_SRC}" "${_CFG_CONTENT}")

# Generate include/mtdev-plumbing.h and include/mtdev-mapping.h if .h.in templates exist
set(INC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/include")
foreach(hdr IN ITEMS mtdev mtdev-plumbing mtdev-mapping)
    if(EXISTS "${INC_DIR}/${hdr}.h.in" AND NOT EXISTS "${INC_DIR}/${hdr}.h")
        configure_file("${INC_DIR}/${hdr}.h.in" "${GEN_DIR}/${hdr}.h" @ONLY)
    endif()
endforeach()

file(GLOB MTDEV_SRCS CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c")

add_library(mtdev SHARED ${MTDEV_SRCS})
set_target_properties(mtdev PROPERTIES
    OUTPUT_NAME "mtdev"
    VERSION "1.0.0"
    SOVERSION "1"
    C_VISIBILITY_PRESET "default"
)

target_compile_definitions(mtdev PRIVATE HAVE_CONFIG_H)

target_include_directories(mtdev
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<BUILD_INTERFACE:${INC_DIR}>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
)

# Generate mtdev.pc
set(PC_DIR "${GEN_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")
set(PC_FILE "${PC_DIR}/mtdev.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: mtdev
Description: Multitouch protocol translation library
Version: ${MTDEV_VERSION}
Libs: -L\${libdir} -lmtdev
Cflags: -I\${includedir}
"
)

install(TARGETS mtdev
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

if(EXISTS "${INC_DIR}")
    install(DIRECTORY "${INC_DIR}/"
        DESTINATION include
        FILES_MATCHING PATTERN "*.h"
    )
endif()

install(FILES
    "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
