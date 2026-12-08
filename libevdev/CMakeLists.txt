cmake_minimum_required(VERSION 3.20)
project(libevdev C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(LIBEVDEV_VERSION_MAJOR 1)
set(LIBEVDEV_VERSION_MINOR 13)
set(LIBEVDEV_VERSION_MICRO 3)
set(LIBEVDEV_VERSION "${LIBEVDEV_VERSION_MAJOR}.${LIBEVDEV_VERSION_MINOR}.${LIBEVDEV_VERSION_MICRO}")

include(CheckIncludeFile)
include(CheckFunctionExists)

check_include_file("linux/input.h" HAVE_LINUX_INPUT_H)
check_include_file("linux/input-event-codes.h" HAVE_LINUX_INPUT_EVENT_CODES_H)
check_include_file("linux/uinput.h" HAVE_LINUX_UINPUT_H)
check_include_file("dev/evdev/input.h" HAVE_DEV_EVDEV_INPUT_H)
check_include_file("dev/evdev/input-event-codes.h" HAVE_DEV_EVDEV_INPUT_EVENT_CODES_H)
check_include_file("dev/evdev/uinput.h" HAVE_DEV_EVDEV_UINPUT_H)
check_include_file("sys/ioctl.h" HAVE_SYS_IOCTL_H)
check_include_file("unistd.h" HAVE_UNISTD_H)
check_include_file("fcntl.h" HAVE_FCNTL_H)
check_include_file("errno.h" HAVE_ERRNO_H)
check_function_exists("posix_fallocate" HAVE_POSIX_FALLOCATE)
check_function_exists("mkostemp" HAVE_MKOSTEMP)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(MAKE_DIRECTORY "${GEN_DIR}")

set(CONFIG_H_GEN "${GEN_DIR}/config.h")
set(CONFIG_H_SRC "${CMAKE_CURRENT_SOURCE_DIR}/config.h")

set(_CFG_CONTENT
"#pragma once
#define PACKAGE \"libevdev\"
#define PACKAGE_VERSION \"${LIBEVDEV_VERSION}\"
")

if(HAVE_LINUX_INPUT_H)
    string(APPEND _CFG_CONTENT "#define HAVE_LINUX_INPUT_H 1\n")
endif()
if(HAVE_LINUX_INPUT_EVENT_CODES_H)
    string(APPEND _CFG_CONTENT "#define HAVE_LINUX_INPUT_EVENT_CODES_H 1\n")
endif()
if(HAVE_LINUX_UINPUT_H)
    string(APPEND _CFG_CONTENT "#define HAVE_LINUX_UINPUT_H 1\n")
endif()
if(HAVE_DEV_EVDEV_INPUT_H)
    string(APPEND _CFG_CONTENT "#define HAVE_DEV_EVDEV_INPUT_H 1\n")
endif()
if(HAVE_DEV_EVDEV_INPUT_EVENT_CODES_H)
    string(APPEND _CFG_CONTENT "#define HAVE_DEV_EVDEV_INPUT_EVENT_CODES_H 1\n")
endif()
if(HAVE_DEV_EVDEV_UINPUT_H)
    string(APPEND _CFG_CONTENT "#define HAVE_DEV_EVDEV_UINPUT_H 1\n")
endif()
if(HAVE_SYS_IOCTL_H)
    string(APPEND _CFG_CONTENT "#define HAVE_SYS_IOCTL_H 1\n")
endif()
if(HAVE_UNISTD_H)
    string(APPEND _CFG_CONTENT "#define HAVE_UNISTD_H 1\n")
endif()
if(HAVE_FCNTL_H)
    string(APPEND _CFG_CONTENT "#define HAVE_FCNTL_H 1\n")
endif()
if(HAVE_ERRNO_H)
    string(APPEND _CFG_CONTENT "#define HAVE_ERRNO_H 1\n")
endif()
if(HAVE_POSIX_FALLOCATE)
    string(APPEND _CFG_CONTENT "#define HAVE_POSIX_FALLOCATE 1\n")
endif()
if(HAVE_MKOSTEMP)
    string(APPEND _CFG_CONTENT "#define HAVE_MKOSTEMP 1\n")
endif()

set(SHIM_LINUX_DIR "${GEN_DIR}/linux")
file(MAKE_DIRECTORY "${SHIM_LINUX_DIR}")

# Shim linux/input.h and linux/input-event-codes.h on FreeBSD using dev/evdev headers
if(NOT HAVE_LINUX_INPUT_H)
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
#include <linux/input-event-codes.h>

#ifndef input_event_sec
#define input_event_sec time.tv_sec
#endif
#ifndef input_event_usec
#define input_event_usec time.tv_usec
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

struct input_id {
    uint16_t bustype;
    uint16_t vendor;
    uint16_t product;
    uint16_t version;
};
")
    endif()
endif()

if(NOT HAVE_LINUX_INPUT_EVENT_CODES_H)
    if(HAVE_DEV_EVDEV_INPUT_EVENT_CODES_H)
        file(WRITE "${SHIM_LINUX_DIR}/input-event-codes.h"
"#pragma once
#include <dev/evdev/input-event-codes.h>
")
    elseif(HAVE_DEV_EVDEV_INPUT_H)
        file(WRITE "${SHIM_LINUX_DIR}/input-event-codes.h"
"#pragma once
#include <dev/evdev/input.h>
")
    else()
        file(WRITE "${SHIM_LINUX_DIR}/input-event-codes.h"
"#pragma once
#define INPUT_PROP_MAX 0x1f
#define INPUT_PROP_CNT (INPUT_PROP_MAX + 1)
#define EV_SYN 0x00
#define EV_KEY 0x01
#define EV_REL 0x02
#define EV_ABS 0x03
#define EV_MSC 0x04
#define EV_SW 0x05
#define EV_LED 0x11
#define EV_SND 0x12
#define EV_REP 0x14
#define EV_FF 0x15
#define EV_PWR 0x16
#define EV_FF_STATUS 0x17
#define EV_MAX 0x1f
#define EV_CNT (EV_MAX + 1)
#define SYN_REPORT 0
#define SYN_CONFIG 1
#define SYN_MT_REPORT 2
#define SYN_DROPPED 3
#define SYN_MAX 0xf
#define SYN_CNT (SYN_MAX + 1)
#define KEY_MAX 0x2ff
#define KEY_CNT (KEY_MAX + 1)
#define REL_MAX 0x0f
#define REL_CNT (REL_MAX + 1)
#define ABS_MAX 0x3f
#define ABS_CNT (ABS_MAX + 1)
#define MSC_MAX 0x07
#define MSC_CNT (MSC_MAX + 1)
#define SW_MAX 0x0f
#define SW_CNT (SW_MAX + 1)
#define LED_MAX 0x0f
#define LED_CNT (LED_MAX + 1)
#define SND_MAX 0x07
#define SND_CNT (SND_MAX + 1)
#define REP_MAX 0x01
#define REP_CNT (REP_MAX + 1)
#define FF_MAX 0x7f
#define FF_CNT (FF_MAX + 1)
")
    endif()
endif()

if(NOT HAVE_LINUX_UINPUT_H)
    if(HAVE_DEV_EVDEV_UINPUT_H)
        file(WRITE "${SHIM_LINUX_DIR}/uinput.h"
"#pragma once
#include <dev/evdev/uinput.h>
")
    else()
        file(WRITE "${SHIM_LINUX_DIR}/uinput.h"
"#pragma once
#include <stdint.h>
#include <sys/ioctl.h>
#include <linux/input.h>

#define UINPUT_MAX_NAME_SIZE 80

struct uinput_user_dev {
    char name[UINPUT_MAX_NAME_SIZE];
    struct input_id id;
    uint32_t ff_effects_max;
    int32_t absmax[ABS_CNT];
    int32_t absmin[ABS_CNT];
    int32_t absfuzz[ABS_CNT];
    int32_t absflat[ABS_CNT];
};

#ifndef UI_DEV_CREATE
#define UI_DEV_CREATE _IO('U', 1)
#endif
#ifndef UI_DEV_DESTROY
#define UI_DEV_DESTROY _IO('U', 2)
#endif
#ifndef UI_SET_EVBIT
#define UI_SET_EVBIT _IOW('U', 100, int)
#endif
#ifndef UI_SET_KEYBIT
#define UI_SET_KEYBIT _IOW('U', 101, int)
#endif
#ifndef UI_SET_RELBIT
#define UI_SET_RELBIT _IOW('U', 102, int)
#endif
#ifndef UI_SET_ABSBIT
#define UI_SET_ABSBIT _IOW('U', 103, int)
#endif
#ifndef UI_SET_MSCBIT
#define UI_SET_MSCBIT _IOW('U', 104, int)
#endif
#ifndef UI_SET_LEDBIT
#define UI_SET_LEDBIT _IOW('U', 105, int)
#endif
#ifndef UI_SET_SNDBIT
#define UI_SET_SNDBIT _IOW('U', 106, int)
#endif
#ifndef UI_SET_FFBIT
#define UI_SET_FFBIT _IOW('U', 107, int)
#endif
#ifndef UI_SET_PHYS
#define UI_SET_PHYS _IOW('U', 108, char*)
#endif
#ifndef UI_SET_SWBIT
#define UI_SET_SWBIT _IOW('U', 109, int)
#endif
#ifndef UI_SET_PROPBIT
#define UI_SET_PROPBIT _IOW('U', 110, int)
#endif
")
    endif()
endif()

file(WRITE "${CONFIG_H_GEN}" "${_CFG_CONTENT}")
file(WRITE "${CONFIG_H_SRC}" "${_CFG_CONTENT}")

set(EVDEV_DIR "${CMAKE_CURRENT_SOURCE_DIR}/libevdev")
set(LIBEVDEV_INC_GEN "${GEN_DIR}/libevdev")
file(MAKE_DIRECTORY "${LIBEVDEV_INC_GEN}")

# Generate event-names.h directly from system input-event-codes.h / input.h
set(EVENT_NAMES_GEN "${LIBEVDEV_INC_GEN}/event-names.h")
set(EVENT_NAMES_SRC "${EVDEV_DIR}/event-names.h")

set(_SRC_HEADERS "")
if(EXISTS "/usr/include/dev/evdev/input-event-codes.h")
    list(APPEND _SRC_HEADERS "/usr/include/dev/evdev/input-event-codes.h")
endif()
if(EXISTS "/usr/include/dev/evdev/input.h")
    list(APPEND _SRC_HEADERS "/usr/include/dev/evdev/input.h")
endif()
if(EXISTS "/usr/include/linux/input-event-codes.h")
    list(APPEND _SRC_HEADERS "/usr/include/linux/input-event-codes.h")
endif()
if(EXISTS "/usr/include/linux/input.h")
    list(APPEND _SRC_HEADERS "/usr/include/linux/input.h")
endif()

set(_EV_ENTRIES "")
set(_CODE_ENTRIES "")
set(_TOOL_ENTRIES "")
set(_PROP_ENTRIES "")
set(_SEEN_MACROS ";")

foreach(_hdr IN LISTS _SRC_HEADERS)
    file(STRINGS "${_hdr}" _HLINES)
    foreach(_line IN LISTS _HLINES)
        string(STRIP "${_line}" _s)
        if(_s MATCHES "^#define[ \t]+([A-Z][A-Z0-9_]*)[ \t]+")
            set(_m "${CMAKE_MATCH_1}")
            if(_m MATCHES "_(MAX|CNT)$")
                continue()
            endif()
            if(_SEEN_MACROS MATCHES ";${_m};")
                continue()
            endif()
            string(APPEND _SEEN_MACROS "${_m};")

            if(_m MATCHES "^EV_")
                string(APPEND _EV_ENTRIES "    { \"${_m}\", (unsigned int)(${_m}) },\n")
            elseif(_m MATCHES "^(SYN|KEY|BTN|REL|ABS|MSC|SW|LED|SND|REP|FF)_")
                string(APPEND _CODE_ENTRIES "    { \"${_m}\", (unsigned int)(${_m}) },\n")
            elseif(_m MATCHES "^MT_TOOL_")
                string(APPEND _TOOL_ENTRIES "    { \"${_m}\", (unsigned int)(${_m}) },\n")
            elseif(_m MATCHES "^INPUT_PROP_")
                string(APPEND _PROP_ENTRIES "    { \"${_m}\", (unsigned int)(${_m}) },\n")
            endif()
        endif()
    endforeach()
endforeach()

set(_EVENT_NAMES_CONTENT
"#pragma once
#include <stddef.h>
#include <linux/input.h>

struct name_entry {
    const char *name;
    unsigned int value;
};

static const struct name_entry ev_names[] = {
${_EV_ENTRIES}};

static const struct name_entry code_names[] = {
${_CODE_ENTRIES}};

static const struct name_entry tool_type_names[] = {
${_TOOL_ENTRIES}};

static const struct name_entry prop_names[] = {
${_PROP_ENTRIES}};

static const char * const ev_map[EV_MAX + 1] = { NULL };
static const char * const mt_tool_map[MT_TOOL_MAX + 1] = { NULL };
static const int ev_max[EV_MAX + 1] = { 0 };

static const char * const * const event_type_map[EV_MAX + 1] = { NULL };
static const int event_type_max[EV_MAX + 1] = { 0 };
static const char * const * const input_prop_map = NULL;
static const int input_prop_max = 0;
")

file(WRITE "${EVENT_NAMES_GEN}" "${_EVENT_NAMES_CONTENT}")
file(WRITE "${EVENT_NAMES_SRC}" "${_EVENT_NAMES_CONTENT}")

# Collect libevdev C sources under libevdev/ excluding test/util/generator scripts
file(GLOB EVDEV_ALL_SRCS CONFIGURE_DEPENDS "${EVDEV_DIR}/*.c")
set(EVDEV_SRCS "")
foreach(src_file IN LISTS EVDEV_ALL_SRCS)
    get_filename_component(fname "${src_file}" NAME)
    if(fname MATCHES "^(test|make-)")
        continue()
    endif()
    list(APPEND EVDEV_SRCS "${src_file}")
endforeach()

add_library(evdev SHARED ${EVDEV_SRCS})
set_target_properties(evdev PROPERTIES
    OUTPUT_NAME "evdev"
    VERSION "2.3.0"
    SOVERSION "2"
    C_VISIBILITY_PRESET "default"
)

target_compile_definitions(evdev PRIVATE HAVE_CONFIG_H)

target_include_directories(evdev
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<INSTALL_INTERFACE:include/libevdev-1.0>
    PRIVATE
        "${EVDEV_DIR}"
)

# Generate libevdev.pc
set(PC_DIR "${GEN_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")
set(PC_FILE "${PC_DIR}/libevdev.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: libevdev
Description: Linux kernel evdev device wrapper library
Version: ${LIBEVDEV_VERSION}
Libs: -L\${libdir} -levdev
Cflags: -I\${includedir}/libevdev-1.0
"
)

install(TARGETS evdev
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

if(EXISTS "${EVDEV_DIR}/libevdev.h")
    install(FILES "${EVDEV_DIR}/libevdev.h"
        DESTINATION include/libevdev-1.0/libevdev
    )
endif()
if(EXISTS "${EVDEV_DIR}/libevdev-uinput.h")
    install(FILES "${EVDEV_DIR}/libevdev-uinput.h"
        DESTINATION include/libevdev-1.0/libevdev
    )
endif()

install(FILES "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
