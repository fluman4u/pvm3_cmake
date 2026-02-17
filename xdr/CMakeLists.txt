if(NOT PVM_USE_BUILTIN_XDR)
    return()
endif()

set(XDR_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/xdr.c
    ${CMAKE_CURRENT_SOURCE_DIR}/xdr_mem.c
    ${CMAKE_CURRENT_SOURCE_DIR}/xdr_floa.c
)

set(XDR_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/types.h
    ${CMAKE_CURRENT_SOURCE_DIR}/xdr.h
)

add_library(pvm_xdr STATIC ${XDR_SOURCES})

target_include_directories(pvm_xdr
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_SOURCE_DIR}/include
)

target_compile_definitions(pvm_xdr
    PRIVATE
        USEBUILTINXDR
)

if(PVM_ENABLE_SHARED)
    set_target_properties(pvm_xdr PROPERTIES POSITION_INDEPENDENT_CODE ON)
endif()

set_target_properties(pvm_xdr PROPERTIES
    OUTPUT_NAME pvm_xdr
    ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib
)

install(TARGETS pvm_xdr
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

install(FILES ${XDR_HEADERS}
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/pvm3/xdr
)
