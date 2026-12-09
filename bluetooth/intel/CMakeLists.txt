cmake_minimum_required(VERSION 3.20)
project(iwmbt_firmware NONE)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    message(FATAL_ERROR "This CMake file is intended for FreeBSD")
endif()

set(IWMBT_PORT_DIR "/usr/ports/comms/iwmbt-firmware" CACHE PATH "Path to comms/iwmbt-firmware port")
set(IWMBT_SRC_DIR "" CACHE PATH "Optional local directory containing extracted Intel BT firmware")
set(IWMBT_DISTFILE "" CACHE FILEPATH "Optional local archive containing Intel BT firmware")
set(IWMBT_FW_INSTALL_DIR "/usr/local/share/iwmbt-firmware" CACHE PATH "Destination directory for Intel BT firmware")

set(WRK_DIR_PREFIX "${CMAKE_CURRENT_BINARY_DIR}/wrk")
set(STAGE_DIR "${CMAKE_CURRENT_BINARY_DIR}/stage")
file(MAKE_DIRECTORY "${WRK_DIR_PREFIX}" "${STAGE_DIR}")

find_program(FREEBSD_MAKE make REQUIRED)
find_program(TAR_BIN tar)

if(IWMBT_SRC_DIR AND EXISTS "${IWMBT_SRC_DIR}")
    add_custom_target(stage_iwmbt ALL
        COMMAND ${CMAKE_COMMAND} -E copy_directory "${IWMBT_SRC_DIR}" "${STAGE_DIR}"
        COMMENT "Staging Intel Bluetooth firmware from ${IWMBT_SRC_DIR}"
        VERBATIM
    )
elseif(IWMBT_DISTFILE AND EXISTS "${IWMBT_DISTFILE}")
    if(NOT TAR_BIN)
        message(FATAL_ERROR "tar is required to extract ${IWMBT_DISTFILE}")
    endif()
    add_custom_target(stage_iwmbt ALL
        COMMAND ${TAR_BIN} -xf "${IWMBT_DISTFILE}" -C "${STAGE_DIR}"
        COMMENT "Extracting Intel Bluetooth firmware from ${IWMBT_DISTFILE}"
        VERBATIM
    )
elseif(EXISTS "${IWMBT_PORT_DIR}/Makefile")
    add_custom_target(stage_iwmbt ALL
        COMMAND ${CMAKE_COMMAND} -E env "WRKDIRPREFIX=${WRK_DIR_PREFIX}"
            ${FREEBSD_MAKE} -C "${IWMBT_PORT_DIR}" fetch extract patch
        COMMAND ${CMAKE_COMMAND} -E copy_directory "${WRK_DIR_PREFIX}" "${STAGE_DIR}"
        COMMENT "Fetching and staging comms/iwmbt-firmware"
        VERBATIM
    )
else()
    message(FATAL_ERROR
        "Provide IWMBT_SRC_DIR, IWMBT_DISTFILE, or a valid IWMBT_PORT_DIR (/usr/ports/comms/iwmbt-firmware)"
    )
endif()

add_custom_target(install_iwmbt
    COMMAND ${CMAKE_COMMAND} -E make_directory "${IWMBT_FW_INSTALL_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${STAGE_DIR}" "${IWMBT_FW_INSTALL_DIR}"
    DEPENDS stage_iwmbt
    COMMENT "Installing Intel Bluetooth firmware to ${IWMBT_FW_INSTALL_DIR}"
    VERBATIM
)