cmake_minimum_required(VERSION 3.20)
project(openssl_wrapper LANGUAGES C)

# Configure installation prefix and paths to pick up your upstream-built zlib
set(OPENSSL_INSTALL_PREFIX "/usr/local" CACHE PATH "OpenSSL installation prefix")
set(ZLIB_ROOT "/usr/local" CACHE PATH "Path to upstream zlib installation")

# Ensure Perl is located (picks up your upstream Perl build)
find_package(Perl REQUIRED)

# FreeBSD target architecture mapping
if(CMAKE_SYSTEM_PROCESSOR MATCHES "amd64|x86_64")
    set(OPENSSL_TARGET "BSD-x86_64")
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64")
    set(OPENSSL_TARGET "BSD-aarch64")
else()
    set(OPENSSL_TARGET "BSD-generic64")
endif()

# Use FreeBSD native gmake/make
find_program(MAKE_EXE NAMES gmake make REQUIRED)

# Out-of-source build directory inside CMake's binary dir to keep upstream source pristine
set(OPENSSL_BUILD_DIR "${CMAKE_CURRENT_BINARY_DIR}/openssl-build")
file(MAKE_DIRECTORY "${OPENSSL_BUILD_DIR}")

# Stamp files to track build stages cleanly
set(STAMP_CONFIGURE "${OPENSSL_BUILD_DIR}/.stamp_configured")
set(STAMP_BUILD     "${OPENSSL_BUILD_DIR}/.stamp_built")
set(STAMP_INSTALL   "${OPENSSL_BUILD_DIR}/.stamp_installed")

# 1. Configure Step (Invokes upstream Configure via your custom Perl)
add_custom_command(
    OUTPUT "${STAMP_CONFIGURE}"
    COMMAND ${CMAKE_COMMAND} -E env "PERL=${PERL_EXECUTABLE}"
            ${PERL_EXECUTABLE} "${CMAKE_CURRENT_SOURCE_DIR}/Configure"
            ${OPENSSL_TARGET}
            --prefix=${OPENSSL_INSTALL_PREFIX}
            --openssldir=${OPENSSL_INSTALL_PREFIX}/openssl
            --with-zlib-include=${ZLIB_ROOT}/include
            --with-zlib-lib=${ZLIB_ROOT}/lib
            zlib-dynamic
            shared
            threads
            no-tests
    COMMAND ${CMAKE_COMMAND} -E touch "${STAMP_CONFIGURE}"
    WORKING_DIRECTORY "${OPENSSL_BUILD_DIR}"
    COMMENT "Configuring upstream OpenSSL for FreeBSD (${OPENSSL_TARGET})..."
    VERBATIM
)

# 2. Build Step (Parallel build using available cores)
include(ProcessorCount)
ProcessorCount(NPROC)
if(NPROC EQUAL 0)
    set(NPROC 4)
endif()

add_custom_command(
    OUTPUT "${STAMP_BUILD}"
    DEPENDS "${STAMP_CONFIGURE}"
    COMMAND ${MAKE_EXE} -j${NPROC}
    COMMAND ${CMAKE_COMMAND} -E touch "${STAMP_BUILD}"
    WORKING_DIRECTORY "${OPENSSL_BUILD_DIR}"
    COMMENT "Building OpenSSL libraries and binaries..."
    VERBATIM
)

# Default 'all' target triggers Configure -> Build
add_custom_target(openssl_build ALL
    DEPENDS "${STAMP_BUILD}"
)

# 3. Install Target (Installs software without generating bloated HTML manpages)
add_custom_target(openssl_install
    DEPENDS "${STAMP_BUILD}"
    COMMAND ${MAKE_EXE} install_sw install_ssldirs
    COMMAND ${CMAKE_COMMAND} -E touch "${STAMP_INSTALL}"
    WORKING_DIRECTORY "${OPENSSL_BUILD_DIR}"
    COMMENT "Installing OpenSSL to ${OPENSSL_INSTALL_PREFIX}..."
    VERBATIM
)

# 4. Clean Target (Wipes build artifacts and stamps while preserving upstream source)
add_custom_target(openssl_clean
    COMMAND ${MAKE_EXE} distclean || true
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${OPENSSL_BUILD_DIR}"
    COMMENT "Cleaning OpenSSL out-of-source build directory..."
    VERBATIM
)
