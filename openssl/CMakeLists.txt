
cmake_minimum_required(VERSION 3.20)

project(openssl_build NONE)

set(OPENSSL_PREFIX "/usr/local" CACHE PATH "Installation prefix")
set(OPENSSL_CONFIG_DIR "/usr/local/ssl" CACHE PATH "OpenSSL configuration directory")

find_program(PERL_EXECUTABLE perl REQUIRED)
find_program(GNU_MAKE gmake REQUIRED)

add_custom_target(openssl-configure
    COMMAND ${PERL_EXECUTABLE}
            ${CMAKE_SOURCE_DIR}/Configure
            --prefix=${OPENSSL_PREFIX}
            --openssldir=${OPENSSL_CONFIG_DIR}
            --libdir=lib
            shared
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    USES_TERMINAL
    COMMENT "Configuring upstream OpenSSL"
)

add_custom_target(openssl-build ALL
    COMMAND ${GNU_MAKE} -j
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    DEPENDS openssl-configure
    USES_TERMINAL
    COMMENT "Building upstream OpenSSL"
)

add_custom_target(openssl-test
    COMMAND ${GNU_MAKE} test
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    DEPENDS openssl-build
    USES_TERMINAL
    COMMENT "Testing OpenSSL"
)

add_custom_target(openssl-install
    COMMAND ${GNU_MAKE} install_sw
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    DEPENDS openssl-build
    USES_TERMINAL
    COMMENT "Installing OpenSSL"
)
