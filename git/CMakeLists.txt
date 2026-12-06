cmake_minimum_required(VERSION 3.20)
project(git_wrapper LANGUAGES C)

set(GIT_INSTALL_PREFIX "/usr/local" CACHE PATH "Git installation prefix")
set(ZLIB_ROOT "/usr/local" CACHE PATH "Path to upstream zlib installation")
set(OPENSSL_ROOT "/usr/local" CACHE PATH "Path to upstream OpenSSL installation")
set(CURL_ROOT "/usr/local" CACHE PATH "Path to upstream curl installation")

find_program(GMAKE_EXE NAMES gmake make REQUIRED)
find_program(PERL_EXE NAMES perl REQUIRED)

# Copy/sync upstream source into an isolated build tree so the source tarball stays untouched
set(GIT_WORK_DIR "${CMAKE_CURRENT_BINARY_DIR}/git-src")
set(STAMP_SYNC      "${GIT_WORK_DIR}/.stamp_synced")
set(STAMP_BUILD     "${GIT_WORK_DIR}/.stamp_built")
set(STAMP_INSTALL   "${GIT_WORK_DIR}/.stamp_installed")

add_custom_command(
    OUTPUT "${STAMP_SYNC}"
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${GIT_WORK_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_CURRENT_SOURCE_DIR}" "${GIT_WORK_DIR}"
    COMMAND ${CMAKE_COMMAND} -E touch "${STAMP_SYNC}"
    COMMENT "Staging clean upstream Git source tree..."
    VERBATIM
)

include(ProcessorCount)
ProcessorCount(NPROC)
if(NPROC EQUAL 0)
    set(NPROC 4)
endif()

# Pass explicit include/lib/rpath flags for upstream zlib, OpenSSL, and curl
set(GIT_EXTRA_CFLAGS
    "-I${ZLIB_ROOT}/include -I${OPENSSL_ROOT}/include -I${CURL_ROOT}/include"
)
set(GIT_EXTRA_LDFLAGS
    "-L${ZLIB_ROOT}/lib -L${OPENSSL_ROOT}/lib -L${CURL_ROOT}/lib -Wl,-rpath,${ZLIB_ROOT}/lib -Wl,-rpath,${OPENSSL_ROOT}/lib -Wl,-rpath,${CURL_ROOT}/lib"
)

# Common Git make arguments: keep curl + openssl, drop optional heavy extras
set(GIT_MAKE_COMMON
    prefix=${GIT_INSTALL_PREFIX}
    PERL_PATH=${PERL_EXE}
    ZLIB_PATH=${ZLIB_ROOT}
    CURLDIR=${CURL_ROOT}
    OPENSSLDIR=${OPENSSL_ROOT}
    NO_EXPAT=1
    NO_GETTEXT=1
    NO_TCLTK=1
    NO_PYTHON=1
    NO_INSTALL_HARDLINKS=1
    CFLAGS=${GIT_EXTRA_CFLAGS}
    LDFLAGS=${GIT_EXTRA_LDFLAGS}
)

# 1. Build target (runs 'all')
add_custom_target(git_build ALL
    DEPENDS "${STAMP_SYNC}"
    COMMAND ${GMAKE_EXE} -C "${GIT_WORK_DIR}" -j${NPROC} ${GIT_MAKE_COMMON} all
    COMMAND ${CMAKE_COMMAND} -E touch "${STAMP_BUILD}"
    COMMENT "Building upstream Git with curl and OpenSSL..."
    VERBATIM
)

# 2. Install target
add_custom_target(git_install
    DEPENDS git_build
    COMMAND ${GMAKE_EXE} -C "${GIT_WORK_DIR}" ${GIT_MAKE_COMMON} install
    COMMAND ${CMAKE_COMMAND} -E touch "${STAMP_INSTALL}"
    COMMENT "Installing Git to ${GIT_INSTALL_PREFIX}..."
    VERBATIM
)

# 3. Clean target (removes staged build tree and build artifacts)
add_custom_target(git_clean
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${GIT_WORK_DIR}" "${STAMP_BUILD}" "${STAMP_INSTALL}"
    COMMENT "Cleaning Git build workspace..."
    VERBATIM
)