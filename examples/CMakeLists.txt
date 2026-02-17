set(PVM_EXAMPLES
    hello
    hello_other
    master1
    slave1
    spmd
    task0
    task1
    task_end
    starter
    inherit1
    inherit2
    inherit3
    inherita
    inheritb
    bwtest
    timing
    timing_slave
    ptest
    mbox
    lmbi
    gmbi
    rme
    mhf_server
    mhf_tickle
)

foreach(example ${PVM_EXAMPLES})
    set(source_file "${CMAKE_CURRENT_SOURCE_DIR}/${example}.c")
    
    if(EXISTS ${source_file})
        add_executable(pvm_${example} ${source_file})
        
        target_link_libraries(pvm_${example}
            PRIVATE
                pvm3_static
        )
        
        if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
            target_link_libraries(pvm_${example} PRIVATE ${RPC_LIBRARY})
        endif()
        
        if(PVM_USE_BUILTIN_XDR)
            target_link_libraries(pvm_${example} PRIVATE pvm_xdr)
        endif()
        
        target_include_directories(pvm_${example}
            PRIVATE
                ${CMAKE_SOURCE_DIR}/include
                ${CMAKE_BINARY_DIR}/include
        )
        
        target_compile_definitions(pvm_${example}
            PRIVATE
                ${PVM_DEFINES}
        )
        
        set_target_properties(pvm_${example} PROPERTIES
            OUTPUT_NAME ${example}
            RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin/examples
        )
    endif()
endforeach()

if(PVM_BUILD_FORTRAN)
    set(FORTRAN_EXAMPLES
        gexample
        hitc
        hitc_slave
        master1
        slave1
        spmd
        taskf
    )
    
    foreach(example ${FORTRAN_EXAMPLES})
        set(source_file "${CMAKE_CURRENT_SOURCE_DIR}/${example}.f")
        
        if(EXISTS ${source_file})
            add_executable(pvm_${example}_f ${source_file})
            
            target_link_libraries(pvm_${example}_f
                PRIVATE
                    fpvm3_static
                    pvm3_static
            )
            
            if(NOT PVM_USE_BUILTIN_XDR AND RPC_LIBRARY)
                target_link_libraries(pvm_${example}_f PRIVATE ${RPC_LIBRARY})
            endif()
            
            if(PVM_USE_BUILTIN_XDR)
                target_link_libraries(pvm_${example}_f PRIVATE pvm_xdr)
            endif()
            
            target_include_directories(pvm_${example}_f
                PRIVATE
                    ${CMAKE_SOURCE_DIR}/include
                    ${CMAKE_BINARY_DIR}/include
            )
            
            set_target_properties(pvm_${example}_f PROPERTIES
                OUTPUT_NAME ${example}
                RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin/examples
            )
        endif()
    endforeach()
endif()

install(DIRECTORY ${CMAKE_BINARY_DIR}/bin/examples/
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/pvm3/bin/examples
    USE_SOURCE_PERMISSIONS
)
