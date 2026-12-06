
cmake_minimum_required(VERSION 3.20)

project(perl_build NONE)

set(PERL_PREFIX "/usr/local" CACHE PATH "Perl installation prefix")

find_program(SHELL_EXECUTABLE sh REQUIRED)

find_program(FREEBSD_MAKE
    NAMES make
    PATHS /usr/bin
    NO_DEFAULT_PATH
    REQUIRED
)

add_custom_target(perl-configure
    COMMAND ${SHELL_EXECUTABLE}
            ${CMAKE_SOURCE_DIR}/Configure
            -des
            -Dprefix=${PERL_PREFIX}
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    USES_TERMINAL
    COMMENT "Configuring upstream Perl"
)

add_custom_target(perl-build ALL
    COMMAND ${FREEBSD_MAKE}
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    DEPENDS perl-configure
    USES_TERMINAL
    COMMENT "Building upstream Perl"
)

add_custom_target(perl-test
    COMMAND ${FREEBSD_MAKE} test
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    DEPENDS perl-build
    USES_TERMINAL
    COMMENT "Testing Perl"
)

add_custom_target(perl-install
    COMMAND ${FREEBSD_MAKE} install
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    DEPENDS perl-build
    USES_TERMINAL
    COMMENT "Installing Perl"
)
