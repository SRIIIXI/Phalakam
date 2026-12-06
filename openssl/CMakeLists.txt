cmake_minimum_required(VERSION 3.20)

project(openssl_build NONE)

set(OPENSSL_PREFIX "/usr/local" CACHE PATH "Installation prefix")
set(OPENSSL_CONFIG_DIR "/usr/local/ssl" CACHE PATH "Configuration directory")

find_program(PERL_EXECUTABLE perl REQUIRED)
find_program(FREEBSD_MAKE make REQUIRED)

add_custom_target(openssl-configure
    COMMAND ${PERL_EXECUTABLE}
            ${CMAKE_SOURCE_DIR}/Configure
            --prefix=${OPENSSL_PREFIX}
            --openssldir=${OPENSSL_CONFIG_DIR}
            --libdir=lib
            shared
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    USES_TERMINAL
)