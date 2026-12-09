cmake_minimum_required(VERSION 3.20)
project(rtlbt_firmware NONE)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    message(FATAL_ERROR "This CMake file is intended for FreeBSD")
endif()

set(RTLBT_PORT_DIR "/usr/ports/comms/rtlbt-firmware" CACHE PATH "Path to comms/rtlbt-firmware port")
set(RTLBT_SRC_DIR "" CACHE PATH "Optional local directory containing extracted RTL BT firmware")
set(RTLBT_DISTFILE "" CACHE FILEPATH "Optional local archive containing RTL BT firmware")
set(RTLBT_FW_INSTALL_DIR "/usr/local/share/rtlbt-firmware" CACHE PATH "Destination directory for RTL BT firmware")

set(WRK_DIR_PREFIX "${CMAKE_CURRENT_BINARY_DIR}/wrk")
set(STAGE_DIR "${CMAKE_CURRENT_BINARY_DIR}/stage")
file(MAKE_DIRECTORY "${WRK_DIR_PREFIX}" "${STAGE_DIR}")

find_program(FREEBSD_MAKE make REQUIRED)
find_program(TAR_BIN tar)

if(RTLBT_SRC_DIR AND EXISTS "${RTLBT_SRC_DIR}")
    add_custom_target(stage_rtlbt ALL
        COMMAND ${CMAKE_COMMAND} -E copy_directory "${RTLBT_SRC_DIR}" "${STAGE_DIR}"
        COMMENT "Staging Realtek Bluetooth firmware from ${RTLBT_SRC_DIR}"
        VERBATIM
    )
elseif(RTLBT_DISTFILE AND EXISTS "${RTLBT_DISTFILE}")
    if(NOT TAR_BIN)
        message(FATAL_ERROR "tar is required to extract ${RTLBT_DISTFILE}")
    endif()
    add_custom_target(stage_rtlbt ALL
        COMMAND ${TAR_BIN} -xf "${RTLBT_DISTFILE}" -C "${STAGE_DIR}"
        COMMENT "Extracting Realtek Bluetooth firmware from ${RTLBT_DISTFILE}"
        VERBATIM
    )
elseif(EXISTS "${RTLBT_PORT_DIR}/Makefile")
    add_custom_target(stage_rtlbt ALL
        COMMAND ${CMAKE_COMMAND} -E env "WRKDIRPREFIX=${WRK_DIR_PREFIX}"
            ${FREEBSD_MAKE} -C "${RTLBT_PORT_DIR}" fetch extract patch
        COMMAND ${CMAKE_COMMAND} -E copy_directory "${WRK_DIR_PREFIX}" "${STAGE_DIR}"
        COMMENT "Fetching and staging comms/rtlbt-firmware"
        VERBATIM
    )
else()
    message(FATAL_ERROR
        "Provide RTLBT_SRC_DIR, RTLBT_DISTFILE, or a valid RTLBT_PORT_DIR (/usr/ports/comms/rtlbt-firmware)"
    )
endif()

add_custom_target(install_rtlbt
    COMMAND ${CMAKE_COMMAND} -E make_directory "${RTLBT_FW_INSTALL_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${STAGE_DIR}" "${RTLBT_FW_INSTALL_DIR}"
    DEPENDS stage_rtlbt
    COMMENT "Installing Realtek Bluetooth firmware to ${RTLBT_FW_INSTALL_DIR}"
    VERBATIM
)