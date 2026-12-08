cmake_minimum_required(VERSION 3.20)
project(wayland C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(WAYLAND_VERSION_MAJOR 1)
set(WAYLAND_VERSION_MINOR 26)
set(WAYLAND_VERSION_MICRO 0)
set(WAYLAND_VERSION "${WAYLAND_VERSION_MAJOR}.${WAYLAND_VERSION_MINOR}.${WAYLAND_VERSION_MICRO}")

include(CheckIncludeFile)
include(CheckSymbolExists)

check_include_file("sys/epoll.h" HAVE_SYS_EPOLL_H)
check_include_file("sys/signalfd.h" HAVE_SYS_SIGNALFD_H)
check_include_file("sys/timerfd.h" HAVE_SYS_TIMERFD_H)
check_symbol_exists("accept4" "sys/socket.h" HAVE_ACCEPT4)
check_symbol_exists("mkostemp" "stdlib.h" HAVE_MKOSTEMP)
check_symbol_exists("posix_fallocate" "fcntl.h" HAVE_POSIX_FALLOCATE)
check_symbol_exists("strndup" "string.h" HAVE_STRNDUP)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(MAKE_DIRECTORY "${GEN_DIR}")

# Place config.h at source root so relative #include "../config.h" from src/ resolves
set(CONFIG_H "${CMAKE_CURRENT_SOURCE_DIR}/config.h")
file(WRITE "${CONFIG_H}" "#pragma once\n")
file(APPEND "${CONFIG_H}" "#define PACKAGE \"wayland\"\n")
file(APPEND "${CONFIG_H}" "#define PACKAGE_VERSION \"${WAYLAND_VERSION}\"\n")
file(APPEND "${CONFIG_H}" "#define WAYLAND_VERSION \"${WAYLAND_VERSION}\"\n")
if(HAVE_SYS_EPOLL_H)
    file(APPEND "${CONFIG_H}" "#define HAVE_SYS_EPOLL_H 1\n")
endif()
if(HAVE_SYS_SIGNALFD_H)
    file(APPEND "${CONFIG_H}" "#define HAVE_SYS_SIGNALFD_H 1\n")
endif()
if(HAVE_SYS_TIMERFD_H)
    file(APPEND "${CONFIG_H}" "#define HAVE_SYS_TIMERFD_H 1\n")
endif()
if(HAVE_ACCEPT4)
    file(APPEND "${CONFIG_H}" "#define HAVE_ACCEPT4 1\n")
endif()
if(HAVE_MKOSTEMP)
    file(APPEND "${CONFIG_H}" "#define HAVE_MKOSTEMP 1\n")
endif()
if(HAVE_POSIX_FALLOCATE)
    file(APPEND "${CONFIG_H}" "#define HAVE_POSIX_FALLOCATE 1\n")
endif()
if(HAVE_STRNDUP)
    file(APPEND "${CONFIG_H}" "#define HAVE_STRNDUP 1\n")
endif()

# FreeBSD compatibility headers and force-includes
if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    set(FREEBSD_COMPAT_H "${GEN_DIR}/freebsd_compat.h")
    file(WRITE "${FREEBSD_COMPAT_H}"
"#pragma once
#include <sys/types.h>
#include <sys/param.h>
#include <sys/ucred.h>
")
    add_compile_options("-include" "${FREEBSD_COMPAT_H}")

    set(SHIM_SYS_DIR "${GEN_DIR}/sys")
    file(MAKE_DIRECTORY "${SHIM_SYS_DIR}")

    if(NOT HAVE_SYS_EPOLL_H)
        file(WRITE "${SHIM_SYS_DIR}/epoll.h"
"#pragma once
#include <sys/types.h>
#include <sys/event.h>
#include <stdint.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>

#define EPOLL_CLOEXEC O_CLOEXEC

#define EPOLLIN  0x0001u
#define EPOLLOUT 0x0004u
#define EPOLLERR 0x0008u
#define EPOLLHUP 0x0010u
#define EPOLLET  (1u << 31)

#define EPOLL_CTL_ADD 1
#define EPOLL_CTL_DEL 2
#define EPOLL_CTL_MOD 3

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

static inline int epoll_create(int size) {
    if (size <= 0) {
        errno = EINVAL;
        return -1;
    }
    return kqueue();
}

static inline int epoll_create1(int flags) {
    int kq = kqueue();
    if (kq < 0) {
        return -1;
    }
    if (flags & EPOLL_CLOEXEC) {
        int cur = fcntl(kq, F_GETFD);
        if (cur < 0 || fcntl(kq, F_SETFD, cur | FD_CLOEXEC) < 0) {
            int saved = errno;
            close(kq);
            errno = saved;
            return -1;
        }
    }
    return kq;
}

static inline int epoll_ctl(int epfd, int op, int fd, struct epoll_event *event) {
    struct kevent kev[2];
    int n = 0;

    if (op == EPOLL_CTL_DEL) {
        EV_SET(&kev[0], fd, EVFILT_READ, EV_DELETE, 0, 0, NULL);
        EV_SET(&kev[1], fd, EVFILT_WRITE, EV_DELETE, 0, 0, NULL);
        kevent(epfd, kev, 2, NULL, 0, NULL);
        return 0;
    }

    uint32_t flags = EV_ADD;
    if (event && (event->events & EPOLLET)) {
        flags |= EV_CLEAR;
    }

    if (event && (event->events & (EPOLLIN | EPOLLERR | EPOLLHUP))) {
        EV_SET(&kev[n++], fd, EVFILT_READ, flags, 0, 0, event->data.ptr);
    } else if (op == EPOLL_CTL_MOD) {
        struct kevent rem;
        EV_SET(&rem, fd, EVFILT_READ, EV_DELETE, 0, 0, NULL);
        kevent(epfd, &rem, 1, NULL, 0, NULL);
    }

    if (event && (event->events & EPOLLOUT)) {
        EV_SET(&kev[n++], fd, EVFILT_WRITE, flags, 0, 0, event->data.ptr);
    } else if (op == EPOLL_CTL_MOD) {
        struct kevent rem;
        EV_SET(&rem, fd, EVFILT_WRITE, EV_DELETE, 0, 0, NULL);
        kevent(epfd, &rem, 1, NULL, 0, NULL);
    }

    if (n == 0) {
        return 0;
    }
    return kevent(epfd, kev, n, NULL, 0, NULL) < 0 ? -1 : 0;
}

static inline int epoll_wait(int epfd, struct epoll_event *events, int maxevents, int timeout) {
    if (maxevents <= 0 || !events) {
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
    for (int i = 0; i < nev; ++i) {
        uint32_t ev = 0;
        if (kevs[i].filter == EVFILT_READ) {
            ev |= EPOLLIN;
        } else if (kevs[i].filter == EVFILT_WRITE) {
            ev |= EPOLLOUT;
        }
        if (kevs[i].flags & EV_EOF) {
            ev |= EPOLLHUP;
        }
        if (kevs[i].flags & EV_ERROR) {
            ev |= EPOLLERR;
        }
        events[out].events = ev;
        events[out].data.ptr = kevs[i].udata;
        out++;
    }

    free(kevs);
    return out;
}
")
    endif()

    if(NOT HAVE_SYS_SIGNALFD_H)
        file(WRITE "${SHIM_SYS_DIR}/signalfd.h"
"#pragma once
#include <sys/types.h>
#include <sys/event.h>
#include <signal.h>
#include <stdint.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>

#define SFD_CLOEXEC  O_CLOEXEC
#define SFD_NONBLOCK O_NONBLOCK

struct signalfd_siginfo {
    uint32_t ssi_signo;
    int32_t  ssi_errno;
    int32_t  ssi_code;
    uint32_t ssi_pid;
    uint32_t ssi_uid;
    int32_t  ssi_fd;
    uint32_t ssi_tid;
    uint32_t ssi_band;
    uint32_t ssi_overrun;
    uint32_t ssi_trapno;
    int32_t  ssi_status;
    int32_t  ssi_int;
    uint64_t ssi_ptr;
    uint64_t ssi_utime;
    uint64_t ssi_stime;
    uint64_t ssi_addr;
    uint16_t ssi_addr_lsb;
    uint16_t __pad2;
    int32_t  ssi_syscall;
    uint64_t ssi_call_addr;
    uint32_t ssi_arch;
    uint8_t  __pad[28];
};

static inline int signalfd(int fd, const sigset_t *mask, int flags) {
    (void)fd;
    (void)mask;
    (void)flags;
    errno = ENOSYS;
    return -1;
}
")
    endif()

    if(NOT HAVE_SYS_TIMERFD_H)
        file(WRITE "${SHIM_SYS_DIR}/timerfd.h"
"#pragma once
#include <sys/types.h>
#include <time.h>
#include <fcntl.h>
#include <errno.h>

#define TFD_CLOEXEC  O_CLOEXEC
#define TFD_NONBLOCK O_NONBLOCK
#define TFD_TIMER_ABSTIME 1

static inline int timerfd_create(int clockid, int flags) {
    (void)clockid;
    (void)flags;
    errno = ENOSYS;
    return -1;
}

static inline int timerfd_settime(int fd, int flags, const struct itimerspec *new_value, struct itimerspec *old_value) {
    (void)fd;
    (void)flags;
    (void)new_value;
    (void)old_value;
    errno = ENOSYS;
    return -1;
}
")
    endif()
endif()

# Generate wayland-version.h into both GEN_DIR and src/ so direct or relative includes find it
set(WL_VERSION_H "${GEN_DIR}/wayland-version.h")
set(WL_SRC_VERSION_H "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-version.h")
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-version.h.in")
    configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-version.h.in"
        "${WL_VERSION_H}"
        @ONLY
    )
    configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-version.h.in"
        "${WL_SRC_VERSION_H}"
        @ONLY
    )
else()
    set(_WL_VER_CONTENT
"#ifndef WAYLAND_VERSION_H
#define WAYLAND_VERSION_H
#define WAYLAND_VERSION_MAJOR ${WAYLAND_VERSION_MAJOR}
#define WAYLAND_VERSION_MINOR ${WAYLAND_VERSION_MINOR}
#define WAYLAND_VERSION_MICRO ${WAYLAND_VERSION_MICRO}
#define WAYLAND_VERSION \"${WAYLAND_VERSION}\"
#endif
")
    file(WRITE "${WL_VERSION_H}" "${_WL_VER_CONTENT}")
    file(WRITE "${WL_SRC_VERSION_H}" "${_WL_VER_CONTENT}")
endif()

# Locate expat and libffi in /usr/local or CMAKE_PREFIX_PATH
find_path(EXPAT_INCLUDE_DIR NAMES expat.h HINTS /usr/local/include)
find_library(EXPAT_LIBRARY NAMES expat HINTS /usr/local/lib)

find_path(FFI_INCLUDE_DIR NAMES ffi.h HINTS /usr/local/include)
find_library(FFI_LIBRARY NAMES ffi HINTS /usr/local/lib)

if(NOT EXPAT_INCLUDE_DIR OR NOT EXPAT_LIBRARY)
    message(FATAL_ERROR "expat not found; install expat to /usr/local first")
endif()
if(NOT FFI_INCLUDE_DIR OR NOT FFI_LIBRARY)
    message(FATAL_ERROR "libffi not found; install libffi to /usr/local first")
endif()

# 1. wayland-scanner host/target tool
set(WL_SCANNER_SRCS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/scanner.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-util.c"
)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-os.c")
    list(APPEND WL_SCANNER_SRCS "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-os.c")
endif()

add_executable(wayland-scanner ${WL_SCANNER_SRCS})
set_source_files_properties("${CMAKE_CURRENT_SOURCE_DIR}/src/scanner.c" PROPERTIES
    OBJECT_DEPENDS "${WL_VERSION_H}"
)
target_include_directories(wayland-scanner PRIVATE
    "${GEN_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}/src"
    "${EXPAT_INCLUDE_DIR}"
)
target_link_libraries(wayland-scanner PRIVATE
    "${EXPAT_LIBRARY}"
)

# 2. Generate protocol code and headers from protocol/wayland.xml
set(WAYLAND_XML "${CMAKE_CURRENT_SOURCE_DIR}/protocol/wayland.xml")
set(WL_PROTOCOL_C "${GEN_DIR}/wayland-protocol.c")
set(WL_CLIENT_HDR "${GEN_DIR}/wayland-client-protocol.h")
set(WL_SERVER_HDR "${GEN_DIR}/wayland-server-protocol.h")

add_custom_command(
    OUTPUT "${WL_PROTOCOL_C}"
    COMMAND wayland-scanner private-code "${WAYLAND_XML}" "${WL_PROTOCOL_C}"
    DEPENDS wayland-scanner "${WAYLAND_XML}"
    VERBATIM
)

add_custom_command(
    OUTPUT "${WL_CLIENT_HDR}"
    COMMAND wayland-scanner client-header "${WAYLAND_XML}" "${WL_CLIENT_HDR}"
    DEPENDS wayland-scanner "${WAYLAND_XML}"
    VERBATIM
)

add_custom_command(
    OUTPUT "${WL_SERVER_HDR}"
    COMMAND wayland-scanner server-header "${WAYLAND_XML}" "${WL_SERVER_HDR}"
    DEPENDS wayland-scanner "${WAYLAND_XML}"
    VERBATIM
)

# 3. Shared core utilities
add_library(wayland_util OBJECT
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-util.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-os.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/connection.c"
)
target_include_directories(wayland_util PRIVATE
    "${GEN_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}/src"
    "${FFI_INCLUDE_DIR}"
)
target_link_libraries(wayland_util PRIVATE "${FFI_LIBRARY}")

# 4. libwayland-client
add_library(wayland-client SHARED
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-client.c"
    "${WL_PROTOCOL_C}"
    "${WL_CLIENT_HDR}"
    $<TARGET_OBJECTS:wayland_util>
)
set_target_properties(wayland-client PROPERTIES VERSION 0.23.0 SOVERSION 0)
target_include_directories(wayland-client
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${FFI_INCLUDE_DIR}"
)
target_link_libraries(wayland-client PRIVATE "${FFI_LIBRARY}" m)

# 5. libwayland-server
set(WL_SERVER_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-server.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-shm.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/event-loop.c"
    "${WL_PROTOCOL_C}"
    "${WL_SERVER_HDR}"
    $<TARGET_OBJECTS:wayland_util>
)
add_library(wayland-server SHARED ${WL_SERVER_SOURCES})
set_target_properties(wayland-server PROPERTIES VERSION 0.23.0 SOVERSION 0)
target_include_directories(wayland-server
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${FFI_INCLUDE_DIR}"
)
target_link_libraries(wayland-server PRIVATE "${FFI_LIBRARY}" m)

# 6. libwayland-cursor (if present)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/cursor/wayland-cursor.c")
    file(GLOB WL_CURSOR_SRCS "${CMAKE_CURRENT_SOURCE_DIR}/cursor/*.c")
    add_library(wayland-cursor SHARED ${WL_CURSOR_SRCS})
    set_target_properties(wayland-cursor PROPERTIES VERSION 0.23.0 SOVERSION 0)
    target_include_directories(wayland-cursor
        PUBLIC
            $<BUILD_INTERFACE:${GEN_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/cursor>
            $<INSTALL_INTERFACE:include>
    )
    target_link_libraries(wayland-cursor PRIVATE wayland-client)
endif()

# 7. libwayland-egl (if present)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/egl/wayland-egl.c")
    add_library(wayland-egl SHARED
        "${CMAKE_CURRENT_SOURCE_DIR}/egl/wayland-egl.c"
    )
    set_target_properties(wayland-egl PROPERTIES VERSION 1.0.0 SOVERSION 1)
    target_include_directories(wayland-egl
        PUBLIC
            $<BUILD_INTERFACE:${GEN_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/egl>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
            $<INSTALL_INTERFACE:include>
    )
endif()

# Generate pkg-config files
set(PC_DIR "${GEN_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")

foreach(pc_name IN ITEMS wayland-client wayland-server wayland-cursor wayland-egl)
    set(pc_file "${PC_DIR}/${pc_name}.pc")
    file(WRITE "${pc_file}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: ${pc_name}
Description: Wayland ${pc_name} library
Version: ${WAYLAND_VERSION}
Libs: -L\${libdir} -l${pc_name}
Cflags: -I\${includedir}
")
endforeach()

# Install targets, headers, protocols, and .pc files
install(TARGETS wayland-scanner wayland-client wayland-server
    RUNTIME DESTINATION bin
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
)

if(TARGET wayland-cursor)
    install(TARGETS wayland-cursor
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib
    )
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/cursor/wayland-cursor.h"
        DESTINATION include
    )
endif()

if(TARGET wayland-egl)
    install(TARGETS wayland-egl
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib
    )
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/egl/wayland-egl-core.h"
        DESTINATION include
    )
endif()

install(FILES
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-util.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-client.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-client-core.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-server.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/wayland-server-core.h"
    "${WL_VERSION_H}"
    "${WL_CLIENT_HDR}"
    "${WL_SERVER_HDR}"
    DESTINATION include
)

install(FILES "${WAYLAND_XML}"
    DESTINATION share/wayland
)

install(FILES
    "${PC_DIR}/wayland-client.pc"
    "${PC_DIR}/wayland-server.pc"
    DESTINATION libdata/pkgconfig
)

if(TARGET wayland-cursor)
    install(FILES "${PC_DIR}/wayland-cursor.pc" DESTINATION libdata/pkgconfig)
endif()

if(TARGET wayland-egl)
    install(FILES "${PC_DIR}/wayland-egl.pc" DESTINATION libdata/pkgconfig)
endif()
