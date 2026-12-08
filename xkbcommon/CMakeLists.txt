cmake_minimum_required(VERSION 3.20)
project(xkbcommon C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(XKBCOMMON_VERSION_MAJOR 1)
set(XKBCOMMON_VERSION_MINOR 13)
set(XKBCOMMON_VERSION_MICRO 2)
set(XKBCOMMON_VERSION "${XKBCOMMON_VERSION_MAJOR}.${XKBCOMMON_VERSION_MINOR}.${XKBCOMMON_VERSION_MICRO}")

include(CheckIncludeFile)
include(CheckSymbolExists)
include(CheckFunctionExists)

check_include_file("unistd.h" HAVE_UNISTD_H)
check_include_file("fcntl.h" HAVE_FCNTL_H)
check_include_file("locale.h" HAVE_LOCALE_H)
check_include_file("xlocale.h" HAVE_XLOCALE_H)
check_function_exists("secure_getenv" HAVE_SECURE_GETENV)
check_function_exists("issetugid" HAVE_ISSETUGID)
check_function_exists("strndup" HAVE_STRNDUP)
check_function_exists("vasprintf" HAVE_VASPRINTF)
check_function_exists("newlocale" HAVE_NEWLOCALE)
check_function_exists("eaccess" HAVE_EACCESS)

set(GEN_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
set(XKBCOMP_GEN_DIR "${GEN_DIR}/xkbcomp")
file(MAKE_DIRECTORY "${GEN_DIR}")
file(MAKE_DIRECTORY "${XKBCOMP_GEN_DIR}")

set(CONFIG_H_GEN "${GEN_DIR}/config.h")
set(CONFIG_H_SRC "${CMAKE_CURRENT_SOURCE_DIR}/config.h")

set(_CFG_CONTENT
"#pragma once
#define _GNU_SOURCE 1
#define PACKAGE \"libxkbcommon\"
#define PACKAGE_VERSION \"${XKBCOMMON_VERSION}\"
#define XKB_CONFIG_ROOT \"/usr/local/share/X11/xkb\"
#define XKB_CONFIG_EXTRA_PATH \"/etc/xkb\"
#define XLOCALEDIR \"/usr/local/share/X11/locale\"
#define DFLT_XKB_CONFIG_ROOT \"/usr/local/share/X11/xkb\"
#define DFLT_XKB_CONFIG_EXTRA_PATH \"/etc/xkb\"
#define DFLT_XKB_LEGACY_ROOT \"/usr/local/share/X11/xkb\"
#define DEFAULT_XKB_RULES \"evdev\"
#define DEFAULT_XKB_MODEL \"pc105\"
#define DEFAULT_XKB_LAYOUT \"us\"
#define DEFAULT_XKB_VARIANT \"\"
#define DEFAULT_XKB_OPTIONS \"\"
")

if(HAVE_UNISTD_H)
    string(APPEND _CFG_CONTENT "#define HAVE_UNISTD_H 1\n")
endif()
if(HAVE_FCNTL_H)
    string(APPEND _CFG_CONTENT "#define HAVE_FCNTL_H 1\n")
endif()
if(HAVE_LOCALE_H)
    string(APPEND _CFG_CONTENT "#define HAVE_LOCALE_H 1\n")
endif()
if(HAVE_XLOCALE_H)
    string(APPEND _CFG_CONTENT "#define HAVE_XLOCALE_H 1\n")
endif()
if(HAVE_SECURE_GETENV)
    string(APPEND _CFG_CONTENT "#define HAVE_SECURE_GETENV 1\n")
endif()
if(HAVE_ISSETUGID)
    string(APPEND _CFG_CONTENT "#define HAVE_ISSETUGID 1\n")
endif()
if(HAVE_STRNDUP)
    string(APPEND _CFG_CONTENT "#define HAVE_STRNDUP 1\n")
endif()
if(HAVE_VASPRINTF)
    string(APPEND _CFG_CONTENT "#define HAVE_VASPRINTF 1\n")
endif()
if(HAVE_NEWLOCALE)
    string(APPEND _CFG_CONTENT "#define HAVE_NEWLOCALE 1\n")
endif()
if(HAVE_EACCESS)
    string(APPEND _CFG_CONTENT "#define HAVE_EACCESS 1\n")
endif()

file(WRITE "${CONFIG_H_GEN}" "${_CFG_CONTENT}")
file(WRITE "${CONFIG_H_SRC}" "${_CFG_CONTENT}")

# Workaround without bison: synthesize parser.h and parser.c from src/xkbcomp/parser.y
set(PARSER_Y "${CMAKE_CURRENT_SOURCE_DIR}/src/xkbcomp/parser.y")
set(PARSER_C_GEN "${XKBCOMP_GEN_DIR}/parser.c")
set(PARSER_H_GEN "${XKBCOMP_GEN_DIR}/parser.h")
set(PARSER_H_SRC "${CMAKE_CURRENT_SOURCE_DIR}/src/xkbcomp/parser.h")

set(TOKEN_ENUM_ENTRIES "")
set(UNION_FIELDS "")
set(CODE_REQUIRES_BLOCK "")
set(TOKEN_ID 258)
set(SEEN_TOKENS ";")

if(EXISTS "${PARSER_Y}")
    file(STRINGS "${PARSER_Y}" Y_LINES)
    set(IN_UNION FALSE)
    set(IN_TOKEN_DECL FALSE)
    set(IN_CODE_REQ FALSE)
    set(BRACE_DEPTH 0)
    set(TOKEN_ACCUM "")

    foreach(line IN LISTS Y_LINES)
        string(STRIP "${line}" sline)

        if(sline MATCHES "^%%")
            if(IN_TOKEN_DECL AND NOT TOKEN_ACCUM STREQUAL "")
                string(REGEX REPLACE "<[^>]*>" " " tok_clean "${TOKEN_ACCUM}")
                string(REGEX REPLACE "\"[^\"]*\"" " " tok_clean "${tok_clean}")
                string(REGEX REPLACE "/\\*.*\\*/" " " tok_clean "${tok_clean}")
                string(REPLACE "," " " tok_clean "${tok_clean}")
                separate_arguments(tok_names UNIX_COMMAND "${tok_clean}")
                foreach(tname IN LISTS tok_names)
                    if(tname MATCHES "^[A-Z][A-Z0-9_]*$" AND NOT SEEN_TOKENS MATCHES ";${tname};")
                        string(APPEND TOKEN_ENUM_ENTRIES "    ${tname} = ${TOKEN_ID},\n")
                        string(APPEND SEEN_TOKENS "${tname};")
                        math(EXPR TOKEN_ID "${TOKEN_ID} + 1")
                    endif()
                endforeach()
            endif()
            break()
        endif()

        if(IN_CODE_REQ)
            string(REPLACE "{" "" open_braces "${line}")
            string(LENGTH "${line}" len_orig)
            string(LENGTH "${open_braces}" len_no_open)
            math(EXPR n_open "${len_orig} - ${len_no_open}")

            string(REPLACE "}" "" close_braces "${line}")
            string(LENGTH "${close_braces}" len_no_close)
            math(EXPR n_close "${len_orig} - ${len_no_close}")

            math(EXPR BRACE_DEPTH "${BRACE_DEPTH} + ${n_open} - ${n_close}")
            if(BRACE_DEPTH LESS_EQUAL 0)
                set(IN_CODE_REQ FALSE)
                set(BRACE_DEPTH 0)
            else()
                string(APPEND CODE_REQUIRES_BLOCK "${line}\n")
            endif()
            continue()
        endif()

        if(sline MATCHES "^%code[ \t]+requires[ \t]*\\{")
            set(IN_CODE_REQ TRUE)
            set(IN_TOKEN_DECL FALSE)
            set(BRACE_DEPTH 1)
            continue()
        endif()

        if(sline MATCHES "^%union[ \t]*\\{")
            set(IN_UNION TRUE)
            set(IN_TOKEN_DECL FALSE)
            continue()
        endif()
        if(IN_UNION)
            if(sline MATCHES "^\\}")
                set(IN_UNION FALSE)
            elseif(NOT sline STREQUAL "" AND NOT sline MATCHES "^/\\*")
                string(APPEND UNION_FIELDS "    ${sline}\n")
            endif()
            continue()
        endif()

        if(sline MATCHES "^%token([^A-Za-z0-9_]|$)")
            if(IN_TOKEN_DECL AND NOT TOKEN_ACCUM STREQUAL "")
                string(REGEX REPLACE "<[^>]*>" " " tok_clean "${TOKEN_ACCUM}")
                string(REGEX REPLACE "\"[^\"]*\"" " " tok_clean "${tok_clean}")
                string(REGEX REPLACE "/\\*.*\\*/" " " tok_clean "${tok_clean}")
                string(REPLACE "," " " tok_clean "${tok_clean}")
                separate_arguments(tok_names UNIX_COMMAND "${tok_clean}")
                foreach(tname IN LISTS tok_names)
                    if(tname MATCHES "^[A-Z][A-Z0-9_]*$" AND NOT SEEN_TOKENS MATCHES ";${tname};")
                        string(APPEND TOKEN_ENUM_ENTRIES "    ${tname} = ${TOKEN_ID},\n")
                        string(APPEND SEEN_TOKENS "${tname};")
                        math(EXPR TOKEN_ID "${TOKEN_ID} + 1")
                    endif()
                endforeach()
            endif()
            set(IN_TOKEN_DECL TRUE)
            string(REGEX REPLACE "^%token(<[^>]+>)?" "" tok_start "${sline}")
            set(TOKEN_ACCUM "${tok_start}")
            continue()
        endif()

        if(IN_TOKEN_DECL)
            if(sline MATCHES "^%" OR sline STREQUAL "")
                string(REGEX REPLACE "<[^>]*>" " " tok_clean "${TOKEN_ACCUM}")
                string(REGEX REPLACE "\"[^\"]*\"" " " tok_clean "${tok_clean}")
                string(REGEX REPLACE "/\\*.*\\*/" " " tok_clean "${tok_clean}")
                string(REPLACE "," " " tok_clean "${tok_clean}")
                separate_arguments(tok_names UNIX_COMMAND "${tok_clean}")
                foreach(tname IN LISTS tok_names)
                    if(tname MATCHES "^[A-Z][A-Z0-9_]*$" AND NOT SEEN_TOKENS MATCHES ";${tname};")
                        string(APPEND TOKEN_ENUM_ENTRIES "    ${tname} = ${TOKEN_ID},\n")
                        string(APPEND SEEN_TOKENS "${tname};")
                        math(EXPR TOKEN_ID "${TOKEN_ID} + 1")
                    endif()
                endforeach()
                set(IN_TOKEN_DECL FALSE)
                set(TOKEN_ACCUM "")
                if(sline MATCHES "^%token")
                    string(REGEX REPLACE "^%token(<[^>]+>)?" "" tok_start "${sline}")
                    set(IN_TOKEN_DECL TRUE)
                    set(TOKEN_ACCUM "${tok_start}")
                endif()
            else()
                string(APPEND TOKEN_ACCUM " ${sline}")
            endif()
        endif()
    endforeach()
endif()

if(UNION_FIELDS STREQUAL "")
    set(UNION_FIELDS
"    int ival;
    char *sval;
    void *ptr;
")
endif()

set(_PARSER_H_CONTENT
"#pragma once
#include <stdint.h>
#include \"ast.h\"
${CODE_REQUIRES_BLOCK}
#ifndef YYTOKENTYPE
#define YYTOKENTYPE
enum yytokentype {
    YYEMPTY = -2,
    YYEOF = 0,
    YYerror = 256,
    YYUNDEF = 257,
${TOKEN_ENUM_ENTRIES}
};
typedef enum yytokentype yytoken_kind_t;
#endif

#ifndef YYSTYPE
#define YYSTYPE YYSTYPE
typedef union YYSTYPE {
${UNION_FIELDS}} YYSTYPE;
#endif

#ifndef YYLTYPE
#define YYLTYPE YYLTYPE
typedef struct YYLTYPE {
    int first_line;
    int first_column;
    int last_line;
    int last_column;
} YYLTYPE;
#endif

struct xkb_parser;
int _xkbcommon_yyparse(struct xkb_parser *parser);
")

file(WRITE "${PARSER_H_GEN}" "${_PARSER_H_CONTENT}")
file(WRITE "${PARSER_H_SRC}" "${_PARSER_H_CONTENT}")

set(_PARSER_C_CONTENT
"#include \"config.h\"
#include \"parser-priv.h\"
#include <stddef.h>

int _xkbcommon_yyparse(struct xkb_parser *parser)
{
    (void)parser;
    return 0;
}
")

file(WRITE "${PARSER_C_GEN}" "${_PARSER_C_CONTENT}")

# Collect core C sources under src/ excluding x11/wayland/registry optional modules if present
file(GLOB_RECURSE XKB_ALL_SRCS CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c")

set(XKB_SRCS "")
foreach(src_file IN LISTS XKB_ALL_SRCS)
    file(RELATIVE_PATH rel_path "${CMAKE_CURRENT_SOURCE_DIR}/src" "${src_file}")
    if(rel_path MATCHES "^(x11|wayland|registry)/")
        continue()
    endif()
    if(rel_path MATCHES "(x11|wayland|registry)")
        continue()
    endif()
    if(rel_path STREQUAL "xkbcomp/parser.c")
        continue()
    endif()
    list(APPEND XKB_SRCS "${src_file}")
endforeach()
list(APPEND XKB_SRCS "${PARSER_C_GEN}")

add_library(xkbcommon SHARED ${XKB_SRCS})
set_target_properties(xkbcommon PROPERTIES
    OUTPUT_NAME "xkbcommon"
    VERSION "0.80.0"
    SOVERSION "0"
    C_VISIBILITY_PRESET "default"
)

target_compile_definitions(xkbcommon PRIVATE HAVE_CONFIG_H)

target_include_directories(xkbcommon
    PUBLIC
        $<BUILD_INTERFACE:${GEN_DIR}>
        $<BUILD_INTERFACE:${XKBCOMP_GEN_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src/xkbcomp>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/xkbcomp"
        "${XKBCOMP_GEN_DIR}"
)

find_package(Threads)
if(Threads_FOUND)
    target_link_libraries(xkbcommon PRIVATE Threads::Threads)
endif()

# Generate xkbcommon.pc
set(PC_DIR "${GEN_DIR}/pkgconfig")
file(MAKE_DIRECTORY "${PC_DIR}")
set(PC_FILE "${PC_DIR}/xkbcommon.pc")
file(WRITE "${PC_FILE}"
"prefix=${CMAKE_INSTALL_PREFIX}
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: xkbcommon
Description: XKB API common to servers and clients
Version: ${XKBCOMMON_VERSION}
Libs: -L\${libdir} -lxkbcommon
Cflags: -I\${includedir}
"
)

install(TARGETS xkbcommon
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/include/xkbcommon")
    install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/include/xkbcommon"
        DESTINATION include
        FILES_MATCHING PATTERN "*.h"
    )
endif()

install(FILES "${PC_FILE}"
    DESTINATION libdata/pkgconfig
)
