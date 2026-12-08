cmake_minimum_required(VERSION 3.20)
project(libinput C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(LIBINPUT_VERSION_MAJOR 1)
set(LIBINPUT_VERSION_MINOR 27)
set(LIBINPUT_VERSION_MICRO 0)
set(LIBINPUT_VERSION "${LIBINPUT_VERSION_MAJOR}.${LIBINPUT_VERSION_MINOR}.${LIBINPUT_VERSION_MICRO}")
set(LIBINPUT_SO_VERSION 10)

set(IS_FREEBSD FALSE)
if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    set(IS_FREEBSD TRUE)
endif()

include(CheckFunctionExists)
include(CheckIncludeFile)

find_package(PkgConfig QUIET)
if(PKG_CONFIG_FOUND)
    pkg_check_modules(LIBEVDEV QUIET libevdev)
    pkg_check_modules(MTDEV QUIET mtdev)
    pkg_check_modules(UDEV QUIET libudev)
    if(NOT UDEV_FOUND)
        pkg_check_modules(UDEV QUIET libudev-devd)
    endif()
    pkg_check_modules(EPOLL_SHIM QUIET epoll-shim)
endif()

if(NOT MTDEV_FOUND)
    find_path(MTDEV_HDR_DIR NAMES mtdev-plumbing.h mtdev.h HINTS /usr/local/include /usr/include)
    find_library(MTDEV_LIB NAMES mtdev HINTS /usr/local/lib /usr/lib)
    if(MTDEV_HDR_DIR AND MTDEV_LIB)
        set(MTDEV_FOUND TRUE)
        set(MTDEV_INCLUDE_DIRS "${MTDEV_HDR_DIR}")
        set(MTDEV_LIBRARIES "${MTDEV_LIB}")
    endif()
endif()

if(NOT UDEV_FOUND)
    find_path(UDEV_HDR_DIR NAMES libudev.h HINTS /usr/local/include /usr/include)
    find_library(UDEV_LIB NAMES udev HINTS /usr/local/lib /usr/lib)
    if(UDEV_HDR_DIR AND UDEV_LIB)
        set(UDEV_FOUND TRUE)
        set(UDEV_INCLUDE_DIRS "${UDEV_HDR_DIR}")
        set(UDEV_LIBRARIES "${UDEV_LIB}")
    endif()
endif()

if(NOT LIBEVDEV_FOUND)
    find_path(LIBEVDEV_HDR_DIR
        NAMES libevdev/libevdev.h libevdev.h
        HINTS
            /usr/local/include/libevdev-1.0
            /usr/local/include
            /usr/include
    )
    find_library(LIBEVDEV_LIB
        NAMES evdev
        HINTS /usr/local/lib /usr/lib
    )
    if(LIBEVDEV_HDR_DIR AND LIBEVDEV_LIB)
        set(LIBEVDEV_FOUND TRUE)
        set(LIBEVDEV_INCLUDE_DIRS
            "${LIBEVDEV_HDR_DIR}"
            "${LIBEVDEV_HDR_DIR}/libevdev"
        )
        list(REMOVE_DUPLICATES LIBEVDEV_INCLUDE_DIRS)
        set(LIBEVDEV_LIBRARIES "${LIBEVDEV_LIB}")
    else()
        message(FATAL_ERROR "libevdev not found (searched /usr/local/include/libevdev-1.0 and /usr/local/lib)")
    endif()
endif()

if(NOT EPOLL_SHIM_FOUND)
    find_path(EPOLL_SHIM_INC_DIR
        NAMES sys/epoll.h
        HINTS
            /usr/local/include/libepoll-shim
            /usr/local/include
    )
    find_library(EPOLL_SHIM_LIB
        NAMES epoll-shim
        HINTS /usr/local/lib /usr/lib
    )
    if(EPOLL_SHIM_INC_DIR AND EPOLL_SHIM_LIB)
        set(EPOLL_SHIM_FOUND TRUE)
        set(EPOLL_SHIM_INCLUDE_DIRS "${EPOLL_SHIM_INC_DIR}")
        set(EPOLL_SHIM_LIBRARIES "${EPOLL_SHIM_LIB}")
    endif()
endif()

check_function_exists("mkostemp" HAVE_MKOSTEMP)
check_function_exists("posix_fallocate" HAVE_POSIX_FALLOCATE)
check_include_file("sys/epoll.h" HAVE_SYS_EPOLL_H)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(MAKE_DIRECTORY "${GEN_DIR}")

# Included at the end of config.h on FreeBSD so system headers are parsed before
# redirecting strverscmp/versionsort away from static definitions in libinput-versionsort.h.
set(WRAP_HDR "${GEN_DIR}/freebsd_versionsort_wrap.h")
if(IS_FREEBSD)
    file(WRITE "${WRAP_HDR}"
"#pragma once

#include <string.h>
#include <dirent.h>

#define strverscmp __libinput_freebsd_strverscmp
#define versionsort __libinput_freebsd_versionsort
"
    )
endif()

# Provide sys/epoll.h via installed epoll-shim or a kqueue-backed shim header
if(NOT EPOLL_SHIM_FOUND AND NOT HAVE_SYS_EPOLL_H)
    file(MAKE_DIRECTORY "${GEN_DIR}/sys")
    file(WRITE "${GEN_DIR}/sys/epoll.h"
"#pragma once

#include <sys/types.h>
#include <sys/event.h>
#include <sys/time.h>
#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

enum EPOLL_EVENTS {
    EPOLLIN = 0x001,
    EPOLLPRI = 0x002,
    EPOLLOUT = 0x004,
    EPOLLERR = 0x008,
    EPOLLHUP = 0x010,
    EPOLLRDNORM = 0x040,
    EPOLLRDBAND = 0x080,
    EPOLLWRNORM = 0x100,
    EPOLLWRBAND = 0x200,
    EPOLLMSG = 0x400,
    EPOLLRDHUP = 0x2000,
    EPOLLEXCLUSIVE = (1u << 28),
    EPOLLWAKEUP = (1u << 29),
    EPOLLONESHOT = (1u << 30),
    EPOLLET = (1u << 31)
};

#define EPOLL_CTL_ADD 1
#define EPOLL_CTL_DEL 2
#define EPOLL_CTL_MOD 3
#define EPOLL_CLOEXEC O_CLOEXEC

typedef union epoll_data {
    void *ptr;
    int fd;
    uint32_t u32;
    uint64_t u64;
} epoll_data_t;

struct epoll_event {
    uint32_t events;
    epoll_data_t data;
};

static inline int epoll_create(int size)
{
    (void)size;
    return kqueue();
}

static inline int epoll_create1(int flags)
{
    int kq = kqueue();
    if (kq < 0) {
        return -1;
    }
    if (flags & EPOLL_CLOEXEC) {
        int cur = fcntl(kq, F_GETFD);
        if (cur >= 0) {
            fcntl(kq, F_SETFD, cur | FD_CLOEXEC);
        }
    }
    return kq;
}

static inline int epoll_ctl(int epfd, int op, int fd, struct epoll_event *event)
{
    struct kevent kev[2];
    int n = 0;

    if (op == EPOLL_CTL_DEL) {
        EV_SET(&kev[0], (uintptr_t)fd, EVFILT_READ, EV_DELETE, 0, 0, 0);
        EV_SET(&kev[1], (uintptr_t)fd, EVFILT_WRITE, EV_DELETE, 0, 0, 0);
        kevent(epfd, kev, 2, NULL, 0, NULL);
        return 0;
    }

    if (op != EPOLL_CTL_ADD && op != EPOLL_CTL_MOD) {
        errno = EINVAL;
        return -1;
    }

    if (!event) {
        errno = EFAULT;
        return -1;
    }

    uint16_t base_flags = EV_ADD | EV_ENABLE;
    if (event->events & EPOLLONESHOT) {
        base_flags |= EV_ONESHOT;
    }
    if (event->events & EPOLLET) {
        base_flags |= EV_CLEAR;
    }

    if (event->events & (EPOLLIN | EPOLLRDNORM)) {
        EV_SET(&kev[n++], (uintptr_t)fd, EVFILT_READ, base_flags, 0, 0, event->data.ptr);
    } else if (op == EPOLL_CTL_MOD) {
        EV_SET(&kev[n++], (uintptr_t)fd, EVFILT_READ, EV_DELETE, 0, 0, NULL);
    }

    if (event->events & (EPOLLOUT | EPOLLWRNORM)) {
        EV_SET(&kev[n++], (uintptr_t)fd, EVFILT_WRITE, base_flags, 0, 0, event->data.ptr);
    } else if (op == EPOLL_CTL_MOD) {
        EV_SET(&kev[n++], (uintptr_t)fd, EVFILT_WRITE, EV_DELETE, 0, 0, NULL);
    }

    if (n == 0) {
        return 0;
    }

    return kevent(epfd, kev, n, NULL, 0, NULL) < 0 ? -1 : 0;
}

static inline int epoll_wait(int epfd, struct epoll_event *events, int maxevents, int timeout)
{
    if (!events || maxevents <= 0) {
        errno = EINVAL;
        return -1;
    }

    struct kevent *kevs = (struct kevent *)calloc((size_t)maxevents, sizeof(struct kevent));
    if (!kevs) {
        errno = ENOMEM;
        return -1;
    }

    struct timespec ts;
    struct timespec *pts = NULL;
    if (timeout >= 0) {
        ts.tv_sec = timeout / 1000;
        ts.tv_nsec = (timeout % 1000) * 1000000L;
        pts = &ts;
    }

    int nev = kevent(epfd, NULL, 0, kevs, maxevents, pts);
    if (nev < 0) {
        free(kevs);
        return -1;
    }

    int out = 0;
    for (int i = 0; i < nev && out < maxevents; i++) {
        uint32_t ev_mask = 0;
        if (kevs[i].filter == EVFILT_READ) {
            ev_mask |= EPOLLIN;
        }
        if (kevs[i].filter == EVFILT_WRITE) {
            ev_mask |= EPOLLOUT;
        }
        if (kevs[i].flags & EV_EOF) {
            ev_mask |= EPOLLHUP;
        }
        if (kevs[i].flags & EV_ERROR) {
            ev_mask |= EPOLLERR;
        }
        if (ev_mask != 0) {
            events[out].events = ev_mask;
            events[out].data.ptr = kevs[i].udata;
            out++;
        }
    }

    free(kevs);
    return out;
}
"
    )
endif()

# Provide stub libudev.h when libudev is not installed so src/libinput.h and callers compile
if(NOT UDEV_FOUND)
    file(WRITE "${GEN_DIR}/libudev.h"
"#pragma once

#include <sys/types.h>

struct udev;
struct udev_device;
struct udev_list_entry;

static inline struct udev *udev_new(void) { return 0; }
static inline struct udev *udev_ref(struct udev *u) { return u; }
static inline struct udev *udev_unref(struct udev *u) { (void)u; return 0; }

static inline struct udev *udev_device_get_udev(struct udev_device *d) { (void)d; return 0; }
static inline struct udev_device *udev_device_new_from_devnum(struct udev *u, char type, dev_t devnum) { (void)u; (void)type; (void)devnum; return 0; }
static inline struct udev_device *udev_device_new_from_syspath(struct udev *u, const char *syspath) { (void)u; (void)syspath; return 0; }
static inline struct udev_device *udev_device_ref(struct udev_device *d) { return d; }
static inline struct udev_device *udev_device_unref(struct udev_device *d) { (void)d; return 0; }
static inline struct udev_device *udev_device_get_parent(struct udev_device *d) { (void)d; return 0; }
static inline struct udev_device *udev_device_get_parent_with_subsystem_devtype(struct udev_device *d, const char *s, const char *t) { (void)d; (void)s; (void)t; return 0; }
static inline const char *udev_device_get_devnode(struct udev_device *d) { (void)d; return 0; }
static inline const char *udev_device_get_syspath(struct udev_device *d) { (void)d; return 0; }
static inline const char *udev_device_get_sysname(struct udev_device *d) { (void)d; return 0; }
static inline const char *udev_device_get_sysnum(struct udev_device *d) { (void)d; return 0; }
static inline const char *udev_device_get_subsystem(struct udev_device *d) { (void)d; return 0; }
static inline const char *udev_device_get_devtype(struct udev_device *d) { (void)d; return 0; }
static inline const char *udev_device_get_property_value(struct udev_device *d, const char *k) { (void)d; (void)k; return 0; }
static inline const char *udev_device_get_sysattr_value(struct udev_device *d, const char *a) { (void)d; (void)a; return 0; }
static inline struct udev_list_entry *udev_device_get_properties_list_entry(struct udev_device *d) { (void)d; return 0; }
static inline struct udev_list_entry *udev_list_entry_get_next(struct udev_list_entry *e) { (void)e; return 0; }
static inline const char *udev_list_entry_get_name(struct udev_list_entry *e) { (void)e; return 0; }
static inline const char *udev_list_entry_get_value(struct udev_list_entry *e) { (void)e; return 0; }
"
    )
endif()

# Provide stub mtdev headers when mtdev is not installed
if(NOT MTDEV_FOUND)
    file(WRITE "${GEN_DIR}/mtdev.h"
"#pragma once

struct mtdev;
struct input_event;

static inline int mtdev_open(struct mtdev *dev, int fd) { (void)dev; (void)fd; return -1; }
static inline int mtdev_close(struct mtdev *dev) { (void)dev; return 0; }
static inline void mtdev_close_delete(struct mtdev *dev) { (void)dev; }
static inline int mtdev_poll(struct mtdev *dev, int fd, int timeout) { (void)dev; (void)fd; (void)timeout; return 0; }
static inline int mtdev_idle(struct mtdev *dev, int fd, int mstimeout) { (void)dev; (void)fd; (void)mstimeout; return 1; }
static inline int mtdev_get(struct mtdev *dev, int fd, struct input_event *ev, int ev_cnt) { (void)dev; (void)fd; (void)ev; (void)ev_cnt; return 0; }
"
    )
    file(WRITE "${GEN_DIR}/mtdev-plumbing.h"
"#pragma once

#include <mtdev.h>

struct mtdev_caps {
    int has_mt;
    int has_slot;
    int has_abs;
    int slot_min;
    int slot_max;
};

static inline int mtdev_init(struct mtdev *dev, int fd) { (void)dev; (void)fd; return -1; }
static inline int mtdev_configure(struct mtdev *dev, int fd) { (void)dev; (void)fd; return -1; }
static inline int mtdev_new_open(int fd, struct mtdev **dev) { (void)fd; (void)dev; return -1; }
"
    )
endif()

# Generate libinput-version.h
set(VER_HDR "${GEN_DIR}/libinput-version.h")
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/libinput-version.h.in")
    set(LIBINPUT_VERSION_MAJOR "${LIBINPUT_VERSION_MAJOR}")
    set(LIBINPUT_VERSION_MINOR "${LIBINPUT_VERSION_MINOR}")
    set(LIBINPUT_VERSION_MICRO "${LIBINPUT_VERSION_MICRO}")
    set(LIBINPUT_VERSION "${LIBINPUT_VERSION}")
    configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/src/libinput-version.h.in"
        "${VER_HDR}"
        @ONLY
    )
else()
    file(WRITE "${VER_HDR}"
"#pragma once

#define LIBINPUT_VERSION_MAJOR ${LIBINPUT_VERSION_MAJOR}
#define LIBINPUT_VERSION_MINOR ${LIBINPUT_VERSION_MINOR}
#define LIBINPUT_VERSION_MICRO ${LIBINPUT_VERSION_MICRO}
#define LIBINPUT_VERSION \"${LIBINPUT_VERSION}\"
"
    )
endif()

# Generate config.h for libinput sources
set(CFG_HDR "${GEN_DIR}/config.h")
file(WRITE "${CFG_HDR}"
"#pragma once

#ifdef unix
#undef unix
#endif

#define HAVE_LIBEVDEV 1
#define LIBINPUT_QUIRKS_DIR \"${CMAKE_INSTALL_PREFIX}/share/libinput\"
#define LIBINPUT_QUIRKS_OVERRIDE_FILE \"/etc/libinput/local-overrides.quirks\"
#define LIBINPUT_QUIRKS_SRCDIR \"${CMAKE_CURRENT_SOURCE_DIR}/data\"
#define HTTP_DOC_LINK \"https://wayland.freedesktop.org/libinput/doc/${LIBINPUT_VERSION}/\"
"
)

if(MTDEV_FOUND)
    file(APPEND "${CFG_HDR}" "#define HAVE_MTDEV 1\n")
endif()
if(UDEV_FOUND)
    file(APPEND "${CFG_HDR}" "#define HAVE_LIBUDEV 1\n")
endif()
if(HAVE_MKOSTEMP)
    file(APPEND "${CFG_HDR}" "#define HAVE_MKOSTEMP 1\n")
endif()
if(HAVE_POSIX_FALLOCATE)
    file(APPEND "${CFG_HDR}" "#define HAVE_POSIX_FALLOCATE 1\n")
endif()
if(HAVE_SYS_EPOLL_H OR EPOLL_SHIM_FOUND OR IS_FREEBSD)
    file(APPEND "${CFG_HDR}" "#define HAVE_EPOLL 1\n")
endif()
if(IS_FREEBSD)
    file(APPEND "${CFG_HDR}"
"#ifndef __BSD_VISIBLE
#define __BSD_VISIBLE 1
#endif
#include <sys/types.h>
#include <sys/param.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dirent.h>
#include <unistd.h>
#include <math.h>
"
    )
endif()

file(APPEND "${CFG_HDR}"
"#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif
#ifndef M_1_PI
#define M_1_PI 0.31830988618379067154
#endif
"
)

if(IS_FREEBSD)
    file(APPEND "${CFG_HDR}" "#include \"freebsd_versionsort_wrap.h\"\n")
endif()

# Collect library C sources recursively under src/, excluding tests and CLI tools
file(GLOB_RECURSE LIBINPUT_CORE_SRCS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c"
)
list(FILTER LIBINPUT_CORE_SRCS EXCLUDE REGEX ".*/test[^/]*\\.c$")
list(FILTER LIBINPUT_CORE_SRCS EXCLUDE REGEX ".*/tools/.*")

if(NOT UDEV_FOUND)
    list(FILTER LIBINPUT_CORE_SRCS EXCLUDE REGEX ".*/udev-seat\\.c$")
endif()

if(NOT LIBINPUT_CORE_SRCS)
    message(FATAL_ERROR "No libinput sources found under ${CMAKE_CURRENT_SOURCE_DIR}/src")
endif()

add_library(input SHARED ${LIBINPUT_CORE_SRCS})
set_target_properties(input PROPERTIES
    OUTPUT_NAME "input"
    VERSION "${LIBINPUT_SO_VERSION}.0.0"
    SOVERSION "${LIBINPUT_SO_VERSION}"
)

target_compile_options(input PRIVATE
    "-include" "${CFG_HDR}"
    "-Wno-unused-parameter"
)

target_include_directories(input
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}"
        "${CMAKE_CURRENT_SOURCE_DIR}/include"
        ${LIBEVDEV_INCLUDE_DIRS}
        ${MTDEV_INCLUDE_DIRS}
        ${UDEV_INCLUDE_DIRS}
        ${EPOLL_SHIM_INCLUDE_DIRS}
)

target_link_libraries(input PRIVATE
    ${LIBEVDEV_LIBRARIES}
    ${MTDEV_LIBRARIES}
    ${UDEV_LIBRARIES}
    ${EPOLL_SHIM_LIBRARIES}
    m
)

# Install quirks data if present
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/data")
    install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/data/"
        DESTINATION share/libinput
        FILES_MATCHING PATTERN "*.quirks"
    )
endif()

# Generate libinput.pc
set(PC_FILE "${GEN_DIR}/libinput.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: libinput
Description: Input device library
Version: ${LIBINPUT_VERSION}
Libs: -L\${libdir} -linput
Cflags: -I\${includedir}
"
)

install(TARGETS input
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/libinput.h")
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/src/libinput.h"
        DESTINATION include
    )
endif()

install(FILES "${VER_HDR}"
    DESTINATION include
)

install(FILES "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
