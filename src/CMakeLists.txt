set(PVM_SRC_DIR ${CMAKE_CURRENT_SOURCE_DIR})

set(LIBPVM_SOURCES
    ${PVM_SRC_DIR}/lpvm.c
    ${PVM_SRC_DIR}/lpvmgen.c
    ${PVM_SRC_DIR}/lpvmpack.c
    ${PVM_SRC_DIR}/lpvmcat.c
    ${PVM_SRC_DIR}/lpvmglob.c
    ${PVM_SRC_DIR}/lpvmmpp.c
    ${PVM_SRC_DIR}/lpvmmimd.c
    ${PVM_SRC_DIR}/lpvmshmem.c
    ${PVM_SRC_DIR}/pmsg.c
    ${PVM_SRC_DIR}/pkt.c
    ${PVM_SRC_DIR}/lmsg.c
    ${PVM_SRC_DIR}/host.c
    ${PVM_SRC_DIR}/task.c
    ${PVM_SRC_DIR}/waitc.c
    ${PVM_SRC_DIR}/msgbox.c
    ${PVM_SRC_DIR}/tev.c
    ${PVM_SRC_DIR}/pvmalloc.c
    ${PVM_SRC_DIR}/pvmerr.c
    ${PVM_SRC_DIR}/pvmlog.c
    ${PVM_SRC_DIR}/pvmfrag.c
    ${PVM_SRC_DIR}/nmdclass.c
    ${PVM_SRC_DIR}/pvmcruft.c
    ${PVM_SRC_DIR}/global.c
)

set(PVMD_SOURCES
    ${PVM_SRC_DIR}/pvmd.c
    ${PVM_SRC_DIR}/ddpro.c
    ${PVM_SRC_DIR}/sdpro.c
    ${PVM_SRC_DIR}/tdpro.c
    ${PVM_SRC_DIR}/pvmdpack.c
    ${PVM_SRC_DIR}/pvmdabuf.c
    ${PVM_SRC_DIR}/pvmdunix.c
    ${PVM_SRC_DIR}/pvmdtev.c
    ${PVM_SRC_DIR}/pvmdshmem.c
    ${PVM_SRC_DIR}/hoster.c
)

set(PVM_HEADERS
    ${PVM_SRC_DIR}/global.h
    ${PVM_SRC_DIR}/host.h
    ${PVM_SRC_DIR}/task.h
    ${PVM_SRC_DIR}/waitc.h
    ${PVM_SRC_DIR}/msgbox.h
    ${PVM_SRC_DIR}/pmsg.h
    ${PVM_SRC_DIR}/pkt.h
    ${PVM_SRC_DIR}/lmsg.h
    ${PVM_SRC_DIR}/lpvm.h
    ${PVM_SRC_DIR}/lpvmmisc.h
    ${PVM_SRC_DIR}/bfunc.h
    ${PVM_SRC_DIR}/listmac.h
    ${PVM_SRC_DIR}/pvmalloc.h
    ${PVM_SRC_DIR}/pvmfrag.h
    ${PVM_SRC_DIR}/pvmdabuf.h
    ${PVM_SRC_DIR}/pvmdmp.h
    ${PVM_SRC_DIR}/pvmmagic.h
    ${PVM_SRC_DIR}/pvmmimd.h
    ${PVM_SRC_DIR}/pvmshmem.h
    ${PVM_SRC_DIR}/pvmshmmsg.h
    ${PVM_SRC_DIR}/mppchunk.h
    ${PVM_SRC_DIR}/mppmsg.h
    ${PVM_SRC_DIR}/tevmac.h
    ${PVM_SRC_DIR}/tvdefs.h
)

add_library(pvm3_core OBJECT ${LIBPVM_SOURCES})

target_include_directories(pvm3_core
    PUBLIC
        ${PVM_INCLUDE_DIR}
        ${PVM_SRC_DIR}
        ${CMAKE_SOURCE_DIR}/include
        ${CMAKE_BINARY_DIR}/include
)

target_compile_definitions(pvm3_core
    PUBLIC
        ${PVM_DEFINES}
)

if(NOT PVM_USE_BUILTIN_XDR AND RPC_FOUND)
    target_include_directories(pvm3_core PUBLIC ${RPC_INCLUDE_DIR})
    if(TIRPC_FOUND)
        target_include_directories(pvm3_core PUBLIC "${RPC_INCLUDE_DIR}/tirpc")
    endif()
endif()

if(PVM_USE_BUILTIN_XDR)
    target_include_directories(pvm3_core PUBLIC ${CMAKE_SOURCE_DIR}/xdr)
endif()

if(PVM_ENABLE_SHARED)
    set_target_properties(pvm3_core PROPERTIES POSITION_INDEPENDENT_CODE ON)
endif()

add_library(pvm3_static STATIC $<TARGET_OBJECTS:pvm3_core>)
set_target_properties(pvm3_static PROPERTIES OUTPUT_NAME pvm3)

if(PVM_ENABLE_SHARED)
    add_library(pvm3_shared SHARED $<TARGET_OBJECTS:pvm3_core>)
    set_target_properties(pvm3_shared PROPERTIES 
        OUTPUT_NAME pvm3
        VERSION ${PROJECT_VERSION}
        SOVERSION ${PROJECT_VERSION_MAJOR}
    )
endif()

if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
    target_link_libraries(pvm3_static PUBLIC ${RPC_LIBRARY})
    if(PVM_ENABLE_SHARED)
        target_link_libraries(pvm3_shared PUBLIC ${RPC_LIBRARY})
    endif()
endif()

if(PVM_USE_BUILTIN_XDR)
    add_dependencies(pvm3_static pvm_xdr)
    target_link_libraries(pvm3_static PUBLIC pvm_xdr)
    if(PVM_ENABLE_SHARED)
        add_dependencies(pvm3_shared pvm_xdr)
        target_link_libraries(pvm3_shared PUBLIC pvm_xdr)
    endif()
endif()

add_executable(pvmd3 ${PVMD_SOURCES})

target_link_libraries(pvmd3
    PRIVATE
        pvm3_static
)

if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
    target_link_libraries(pvmd3 PRIVATE ${RPC_LIBRARY})
endif()

if(PVM_USE_BUILTIN_XDR)
    target_link_libraries(pvmd3 PRIVATE pvm_xdr)
endif()

target_include_directories(pvmd3
    PRIVATE
        ${PVM_SRC_DIR}
        ${CMAKE_SOURCE_DIR}/include
        ${CMAKE_BINARY_DIR}/include
        ${CMAKE_SOURCE_DIR}/xdr
)

target_compile_definitions(pvmd3
    PRIVATE
        ${PVM_DEFINES}
)

set_target_properties(pvmd3 PROPERTIES 
    OUTPUT_NAME pvmd3
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

install(TARGETS pvm3_static
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

if(PVM_ENABLE_SHARED)
    install(TARGETS pvm3_shared
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
endif()

install(TARGETS pvmd3
    RUNTIME DESTINATION ${CMAKE_INSTALL_LIBDIR}/pvm3
)

if(HAVE_READLINE_H)
    find_library(READLINE_LIBRARY NAMES readline)
    find_library(NCURSES_LIBRARY NAMES ncurses curses)
    
    if(READLINE_LIBRARY)
        target_link_libraries(pvm3_static PUBLIC ${READLINE_LIBRARY})
        if(NCURSES_LIBRARY)
            target_link_libraries(pvm3_static PUBLIC ${NCURSES_LIBRARY})
        endif()
    endif()
endif()
