cmake_minimum_required(VERSION 3.12)

project(PVM3 
    VERSION 3.4.6
    LANGUAGES C
    DESCRIPTION "Parallel Virtual Machine System"
)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)

if(CMAKE_VERSION VERSION_GREATER_EQUAL 3.15)
    set(CMAKE_C_EXTENSIONS OFF)
endif()

list(APPEND CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/cmake")

option(PVM_USE_BUILTIN_XDR "Use built-in XDR implementation instead of system RPC" OFF)
option(PVM_BUILD_EXAMPLES "Build example programs" ON)
option(PVM_BUILD_FORTRAN "Build Fortran library (requires Fortran compiler)" OFF)
option(PVM_ENABLE_SHARED "Build shared libraries" OFF)
option(PVM_ENABLE_DEBUG "Enable debug output" OFF)

set(PVM_RSH_COMMAND "/usr/bin/ssh" CACHE STRING "Remote shell command (rsh/ssh)")

include(GNUInstallDirs)
include(CheckIncludeFile)
include(CheckFunctionExists)
include(CheckTypeSize)
include(TestBigEndian)

message(STATUS "")
message(STATUS "================ PVM3 Configuration ================")
message(STATUS "PVM Version: ${PROJECT_VERSION}")
message(STATUS "Build Type: ${CMAKE_BUILD_TYPE}")
message(STATUS "Install Prefix: ${CMAKE_INSTALL_PREFIX}")
message(STATUS "Remote Shell: ${PVM_RSH_COMMAND}")
message(STATUS "")

check_include_file("unistd.h" HAVE_UNISTD_H)
check_include_file("stdlib.h" HAVE_STDLIB_H)
check_include_file("string.h" HAVE_STRING_H)
check_include_file("strings.h" HAVE_STRINGS_H)
check_include_file("sys/time.h" HAVE_SYS_TIME_H)
check_include_file("sys/select.h" HAVE_SYS_SELECT_H)
check_include_file("sys/socket.h" HAVE_SYS_SOCKET_H)
check_include_file("netinet/in.h" HAVE_NETINET_IN_H)
check_include_file("arpa/inet.h" HAVE_ARPA_INET_H)
check_include_file("netdb.h" HAVE_NETDB_H)
check_include_file("pthread.h" HAVE_PTHREAD_H)
check_include_file("readline/readline.h" HAVE_READLINE_H)

check_function_exists("fork" HAVE_FORK)
check_function_exists("gettimeofday" HAVE_GETTIMEOFDAY)
check_function_exists("select" HAVE_SELECT)
check_function_exists("socket" HAVE_SOCKET)
check_function_exists("strerror" HAVE_STRERROR)
check_function_exists("gethostbyname" HAVE_GETHOSTBYNAME)

test_big_endian(WORDS_BIGENDIAN)

check_type_size("int" SIZEOF_INT)
check_type_size("long" SIZEOF_LONG)
check_type_size("void*" SIZEOF_VOIDP)

set(RPC_FOUND FALSE)
set(RPC_LIBRARY "")
set(RPC_INCLUDE_DIR "")

if(NOT PVM_USE_BUILTIN_XDR)
    message(STATUS "Searching for RPC/XDR library...")
    
    find_package(TIRPC QUIET)
    
    if(TIRPC_FOUND)
        message(STATUS "Found TI-RPC: ${TIRPC_LIBRARIES}")
        set(RPC_FOUND TRUE)
        set(RPC_LIBRARY ${TIRPC_LIBRARIES})
        set(RPC_INCLUDE_DIR ${TIRPC_INCLUDE_DIRS})
        set(RPC_TYPE "TIRPC")
    else()
        find_path(RPC_INCLUDE_DIR 
            NAMES rpc/xdr.h rpc/types.h
            PATHS /usr/include /usr/local/include
        )
        
        find_library(RPC_LIBRARY 
            NAMES rpc tirpc
            PATHS /usr/lib /usr/local/lib /usr/lib/x86_64-linux-gnu
        )
        
        if(RPC_INCLUDE_DIR AND EXISTS "${RPC_INCLUDE_DIR}/rpc/xdr.h")
            message(STATUS "Found legacy RPC headers: ${RPC_INCLUDE_DIR}")
            set(RPC_FOUND TRUE)
            set(RPC_TYPE "LEGACY")
        endif()
    endif()
endif()

if(NOT RPC_FOUND)
    message(STATUS "RPC library not found or USE_BUILTIN_XDR=ON")
    message(STATUS "Using built-in XDR implementation")
    set(PVM_USE_BUILTIN_XDR ON CACHE BOOL "Using built-in XDR" FORCE)
    set(RPC_TYPE "BUILTIN")
endif()

message(STATUS "")
message(STATUS "RPC/XDR Configuration:")
message(STATUS "  Type: ${RPC_TYPE}")
message(STATUS "  Use Built-in: ${PVM_USE_BUILTIN_XDR}")
if(RPC_FOUND AND NOT PVM_USE_BUILTIN_XDR)
    message(STATUS "  Include Dir: ${RPC_INCLUDE_DIR}")
    message(STATUS "  Library: ${RPC_LIBRARY}")
endif()
message(STATUS "")

set(PVM_DEFINES "")

list(APPEND PVM_DEFINES "PVM_MAJOR_VERSION=${PROJECT_VERSION_MAJOR}")
list(APPEND PVM_DEFINES "PVM_MINOR_VERSION=${PROJECT_VERSION_MINOR}")
list(APPEND PVM_DEFINES "PVM_PATCH_VERSION=${PROJECT_VERSION_PATCH}")

if(HAVE_STDLIB_H)
    list(APPEND PVM_DEFINES "HASSTDLIB")
endif()

if(HAVE_STRINGS_H AND NOT HAVE_STRING_H)
    list(APPEND PVM_DEFINES "NEEDSTRINGS")
endif()

if(HAVE_STRERROR)
    list(APPEND PVM_DEFINES "USESTRERROR")
endif()

if(WORDS_BIGENDIAN)
    list(APPEND PVM_DEFINES "WORDS_BIGENDIAN")
else()
    list(APPEND PVM_DEFINES "NEEDENDIAN")
endif()

if(SIZEOF_LONG EQUAL 8)
    list(APPEND PVM_DEFINES "LONGIS64")
endif()

if(HAVE_FORK)
    list(APPEND PVM_DEFINES "HASFORK")
else()
    list(APPEND PVM_DEFINES "NOWAIT3")
endif()

list(APPEND PVM_DEFINES "RSHCOMMAND=\"${PVM_RSH_COMMAND}\"")
list(APPEND PVM_DEFINES "SYSVSIGNAL")
list(APPEND PVM_DEFINES "FDSETNOTSTRUCT")
list(APPEND PVM_DEFINES "HASERRORVARS")
list(APPEND PVM_DEFINES "CTIMEISTIMET")
list(APPEND PVM_DEFINES "SYSERRISCONST")
list(APPEND PVM_DEFINES "SYSVSTR")
list(APPEND PVM_DEFINES "SYSVBFUNC")

if(HAVE_READLINE_H)
    list(APPEND PVM_DEFINES "HASREADLINE")
endif()

if(PVM_USE_BUILTIN_XDR)
    list(APPEND PVM_DEFINES "USEBUILTINXDR")
endif()

if(PVM_ENABLE_DEBUG)
    list(APPEND PVM_DEFINES "PVM_DEBUG")
endif()

configure_file(
    "${CMAKE_SOURCE_DIR}/include/pvm_config.h.in"
    "${CMAKE_BINARY_DIR}/include/pvm_config.h"
    @ONLY
)

set(PVM_INCLUDE_DIR "${CMAKE_SOURCE_DIR}/include" "${CMAKE_BINARY_DIR}/include")

if(RPC_FOUND AND NOT PVM_USE_BUILTIN_XDR)
    list(APPEND PVM_INCLUDE_DIR ${RPC_INCLUDE_DIR})
    if(TIRPC_FOUND)
        list(APPEND PVM_INCLUDE_DIR "${RPC_INCLUDE_DIR}/tirpc")
    endif()
endif()

add_subdirectory(xdr)
add_subdirectory(src)

if(PVM_BUILD_FORTRAN)
    enable_language(Fortran)
    add_subdirectory(libfpvm)
endif()

add_subdirectory(console)
add_subdirectory(pvmgs)

if(PVM_BUILD_EXAMPLES)
    add_subdirectory(examples)
endif()

message(STATUS "")
message(STATUS "================ Build Summary ================")
message(STATUS "PVM Version:     ${PROJECT_VERSION}")
message(STATUS "C Compiler:      ${CMAKE_C_COMPILER}")
message(STATUS "RPC/XDR:         ${RPC_TYPE}")
message(STATUS "Build Examples:  ${PVM_BUILD_EXAMPLES}")
message(STATUS "Build Fortran:   ${PVM_BUILD_FORTRAN}")
message(STATUS "Shared Libs:     ${PVM_ENABLE_SHARED}")
message(STATUS "Install Prefix:  ${CMAKE_INSTALL_PREFIX}")
message(STATUS "==============================================")
message(STATUS "")

install(DIRECTORY include/ 
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
    FILES_MATCHING 
    PATTERN "*.h"
    PATTERN "pvmwin.h" EXCLUDE
)

install(FILES 
    "${CMAKE_BINARY_DIR}/include/pvm_config.h"
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)

install(DIRECTORY lib/
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/pvm3
    FILES_MATCHING
    PATTERN "aimk"
    PATTERN "pvm"
    PATTERN "pvmd"
    PATTERN "pvmgetarch"
    PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE
)

install(DIRECTORY man/
    DESTINATION ${CMAKE_INSTALL_MANDIR}
    FILES_MATCHING
    PATTERN "*.1"
    PATTERN "*.3"
)

set(CPACK_PACKAGE_NAME "pvm3")
set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Parallel Virtual Machine System")
set(CPACK_PACKAGE_VENDOR "PVM Development Team")
set(CPACK_PACKAGE_CONTACT "pvm@msr.CSM.ORNL.GOV")

if(UNIX)
    set(CPACK_GENERATOR "TGZ;DEB;RPM")
endif()

include(CPack)
