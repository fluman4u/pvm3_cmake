set(PVMGS_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgs_core.c
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgs_func.c
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgsu_core.c
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgsu_aux.c
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgroups.c
)

set(PVMGS_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgsd.h
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgs_const.h
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgs_decl.h
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgs_ds.h
    ${CMAKE_CURRENT_SOURCE_DIR}/pvmgs_mac.h
)

add_library(gpvm3_static STATIC ${PVMGS_SOURCES})

target_link_libraries(gpvm3_static
    PUBLIC
        pvm3_static
)

if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
    target_link_libraries(gpvm3_static PUBLIC ${RPC_LIBRARY})
endif()

if(PVM_USE_BUILTIN_XDR)
    target_link_libraries(gpvm3_static PUBLIC pvm_xdr)
endif()

target_include_directories(gpvm3_static
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_SOURCE_DIR}/include
        ${CMAKE_BINARY_DIR}/include
        ${CMAKE_SOURCE_DIR}/src
        ${CMAKE_SOURCE_DIR}/xdr
)

target_compile_definitions(gpvm3_static
    PUBLIC
        ${PVM_DEFINES}
)

set_target_properties(gpvm3_static PROPERTIES OUTPUT_NAME gpvm3)

if(PVM_ENABLE_SHARED)
    add_library(gpvm3_shared SHARED ${PVMGS_SOURCES})
    target_link_libraries(gpvm3_shared PUBLIC pvm3_static)
    if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
        target_link_libraries(gpvm3_shared PUBLIC ${RPC_LIBRARY})
    endif()
    if(PVM_USE_BUILTIN_XDR)
        target_link_libraries(gpvm3_shared PUBLIC pvm_xdr)
    endif()
    set_target_properties(gpvm3_shared PROPERTIES 
        OUTPUT_NAME gpvm3
        VERSION ${PROJECT_VERSION}
        SOVERSION ${PROJECT_VERSION_MAJOR}
    )
endif()

add_executable(pvmgs ${CMAKE_CURRENT_SOURCE_DIR}/pvm_gstat.c)

target_link_libraries(pvmgs
    PRIVATE
        gpvm3_static
        pvm3_static
)

if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
    target_link_libraries(pvmgs PRIVATE ${RPC_LIBRARY})
endif()

if(PVM_USE_BUILTIN_XDR)
    target_link_libraries(pvmgs PRIVATE pvm_xdr)
endif()

target_include_directories(pvmgs
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_SOURCE_DIR}/include
        ${CMAKE_BINARY_DIR}/include
        ${CMAKE_SOURCE_DIR}/src
)

target_compile_definitions(pvmgs
    PRIVATE
        ${PVM_DEFINES}
)

set_target_properties(pvmgs PROPERTIES
    OUTPUT_NAME pvmgs
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

install(TARGETS gpvm3_static
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

if(PVM_ENABLE_SHARED)
    install(TARGETS gpvm3_shared
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    )
endif()

install(TARGETS pvmgs
    RUNTIME DESTINATION ${CMAKE_INSTALL_LIBDIR}/pvm3
)
