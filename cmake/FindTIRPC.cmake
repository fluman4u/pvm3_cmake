find_path(TIRPC_INCLUDE_DIR
    NAMES 
        tirpc/rpc/xdr.h
        tirpc/rpc/types.h
    PATHS
        /usr/include
        /usr/local/include
        /usr/include/tirpc
        /usr/local/include/tirpc
        ${CMAKE_INSTALL_PREFIX}/include
    PATH_SUFFIXES
        tirpc
)

find_library(TIRPC_LIBRARY
    NAMES 
        tirpc
    PATHS
        /usr/lib
        /usr/local/lib
        /usr/lib/x86_64-linux-gnu
        /usr/lib/aarch64-linux-gnu
        /usr/lib/i386-linux-gnu
        ${CMAKE_INSTALL_PREFIX}/lib
        ${CMAKE_INSTALL_PREFIX}/lib64
)

include(FindPackageHandleStandardArgs)

find_package_handle_standard_args(TIRPC
    REQUIRED_VARS 
        TIRPC_LIBRARY 
        TIRPC_INCLUDE_DIR
    VERSION_VAR 
        TIRPC_VERSION
)

if(TIRPC_FOUND)
    set(TIRPC_LIBRARIES ${TIRPC_LIBRARY})
    set(TIRPC_INCLUDE_DIRS ${TIRPC_INCLUDE_DIR})
    
    if(NOT TARGET TIRPC::TIRPC)
        add_library(TIRPC::TIRPC UNKNOWN IMPORTED)
        set_target_properties(TIRPC::TIRPC PROPERTIES
            IMPORTED_LOCATION "${TIRPC_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${TIRPC_INCLUDE_DIR}"
        )
    endif()
    
    mark_as_advanced(TIRPC_INCLUDE_DIR TIRPC_LIBRARY)
endif()
