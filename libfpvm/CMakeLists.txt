if(NOT PVM_BUILD_FORTRAN)
    return()
endif()

set(LIBFPVM_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/ftocstr.c
)

set(FORTRAN_WRAPPERS
    pvmfaddhost
    pvmfaddmhf
    pvmfarchcode
    pvmfbarrier
    pvmfbcast
    pvmfbufinfo
    pvmfcatchout
    pvmfconfig
    pvmfdelhost
    pvmfdelinfo
    pvmfdelmhf
    pvmfexit
    pvmffreebuf
    pvmffreectx
    pvmffrzgrp
    pvmfgather
    pvmfgetctx
    pvmfgetinfo
    pvmfgetinst
    pvmfgetopt
    pvmfgetrbuf
    pvmfgetsbuf
    pvmfgettid
    pvmfgsize
    pvmfhalt
    pvmfhostsync
    pvmfinitsend
    pvmfjoingrp
    pvmfkill
    pvmflvgrp
    pvmfmcast
    pvmfmkbuf
    pvmfmstat
    pvmfmytid
    pvmfnewctx
    pvmfnotify
    pvmfnrecv
    pvmfpack
    pvmfparent
    pvmfperror
    pvmfprecv
    pvmfprobe
    pvmfpsend
    pvmfpstat
    pvmfputinfo
    pvmfrecv
    pvmfrecvinfo
    pvmfreduce
    pvmfscatter
    pvmfsend
    pvmfsendsig
    pvmfsetctx
    pvmfsetopt
    pvmfsetrbuf
    pvmfsetsbuf
    pvmfsiblings
    pvmfsleep
    pvmfspawn
    pvmfstartpvmd
    pvmftasks
    pvmftidtoh
    pvmftrecv
    pvmfunpack
)

foreach(wrapper ${FORTRAN_WRAPPERS})
    set(m4_file "${CMAKE_CURRENT_SOURCE_DIR}/${wrapper}.m4")
    set(c_file "${CMAKE_CURRENT_BINARY_DIR}/${wrapper}.c")
    
    if(EXISTS ${m4_file})
        add_custom_command(
            OUTPUT ${c_file}
            COMMAND m4 ${m4_file} > ${c_file}
            DEPENDS ${m4_file}
            COMMENT "Generating ${wrapper}.c from ${wrapper}.m4"
        )
        list(APPEND LIBFPVM_SOURCES ${c_file})
    endif()
endforeach()

add_library(fpvm3_static STATIC ${LIBFPVM_SOURCES})

target_link_libraries(fpvm3_static
    PUBLIC
        pvm3_static
)

target_include_directories(fpvm3_static
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_SOURCE_DIR}/include
        ${CMAKE_BINARY_DIR}/include
)

target_compile_definitions(fpvm3_static
    PUBLIC
        ${PVM_DEFINES}
)

set_target_properties(fpvm3_static PROPERTIES OUTPUT_NAME fpvm3)

if(PVM_ENABLE_SHARED)
    add_library(fpvm3_shared SHARED ${LIBFPVM_SOURCES})
    target_link_libraries(fpvm3_shared PUBLIC pvm3_static)
    set_target_properties(fpvm3_shared PROPERTIES 
        OUTPUT_NAME fpvm3
        VERSION ${PROJECT_VERSION}
        SOVERSION ${PROJECT_VERSION_MAJOR}
    )
endif()

install(TARGETS fpvm3_static
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

if(PVM_ENABLE_SHARED)
    install(TARGETS fpvm3_shared
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    )
endif()

install(FILES 
    ${CMAKE_SOURCE_DIR}/include/fpvm3.h
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)
