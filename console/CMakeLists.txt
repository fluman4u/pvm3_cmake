set(CONSOLE_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/cons.c
    ${CMAKE_CURRENT_SOURCE_DIR}/cmds.c
    ${CMAKE_CURRENT_SOURCE_DIR}/job.c
    ${CMAKE_CURRENT_SOURCE_DIR}/trc.c
)

set(CONSOLE_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/cmd.h
    ${CMAKE_CURRENT_SOURCE_DIR}/job.h
    ${CMAKE_CURRENT_SOURCE_DIR}/myalloc.h
)

add_executable(pvm ${CONSOLE_SOURCES})

target_link_libraries(pvm
    PRIVATE
        pvm3_static
)

if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
    target_link_libraries(pvm PRIVATE ${RPC_LIBRARY})
endif()

if(PVM_USE_BUILTIN_XDR)
    target_link_libraries(pvm PRIVATE pvm_xdr)
endif()

if(HAVE_READLINE_H)
    find_library(READLINE_LIBRARY NAMES readline)
    find_library(NCURSES_LIBRARY NAMES ncurses curses)
    
    if(READLINE_LIBRARY)
        target_link_libraries(pvm PRIVATE ${READLINE_LIBRARY})
        if(NCURSES_LIBRARY)
            target_link_libraries(pvm PRIVATE ${NCURSES_LIBRARY})
        endif()
    endif()
endif()

target_include_directories(pvm
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_SOURCE_DIR}/include
        ${CMAKE_BINARY_DIR}/include
        ${CMAKE_SOURCE_DIR}/src
        ${CMAKE_SOURCE_DIR}/xdr
)

target_compile_definitions(pvm
    PRIVATE
        ${PVM_DEFINES}
)

set_target_properties(pvm PROPERTIES
    OUTPUT_NAME pvm
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

install(TARGETS pvm
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
