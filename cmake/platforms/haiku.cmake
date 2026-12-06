# Haiku specific settings

if(NOT HAIKU)
    return()
endif()

set(HAIKU_APP_SIGNATURE "application/x-vnd.ioquake.${CLIENT_NAME}")

# The data directory in the installation location the binaries are in,
# e.g. /boot/system/data/ioquake3 (see Sys_HaikuDataPath)
add_compile_definitions(HAIKU_DATA_DIRECTORY="${CLIENT_NAME}")

find_program(HAIKU_RC rc)
find_program(HAIKU_XRES xres)
find_program(HAIKU_MIMESET mimeset)

if(HAIKU_RC AND HAIKU_XRES AND HAIKU_MIMESET)
    list(APPEND POST_CONFIGURE_FUNCTIONS finish_haiku_app)
else()
    message(WARNING "rc, xres or mimeset not found; the client will have no icon or app signature")
endif()

# Give the client its app signature, version and icon
function(finish_haiku_app)
    if(NOT TARGET ${CLIENT_BINARY})
        return()
    endif()

    string(REPLACE "." ";" HAIKU_APP_VERSION_LIST "${PROJECT_VERSION}.0.0")
    list(GET HAIKU_APP_VERSION_LIST 0 HAIKU_APP_VERSION_MAJOR)
    list(GET HAIKU_APP_VERSION_LIST 1 HAIKU_APP_VERSION_MIDDLE)

    set(HAIKU_RDEF ${CMAKE_BINARY_DIR}/${CLIENT_NAME}.rdef)
    set(HAIKU_RSRC ${CMAKE_BINARY_DIR}/${CLIENT_NAME}.rsrc)

    configure_file(${CMAKE_SOURCE_DIR}/misc/haiku/ioquake3.rdef.in ${HAIKU_RDEF} @ONLY)

    add_custom_command(OUTPUT ${HAIKU_RSRC}
        COMMAND ${HAIKU_RC} -o ${HAIKU_RSRC} ${HAIKU_RDEF}
        DEPENDS ${HAIKU_RDEF})
    add_custom_target(${CLIENT_BINARY}_rsrc DEPENDS ${HAIKU_RSRC})
    add_dependencies(${CLIENT_BINARY} ${CLIENT_BINARY}_rsrc)

    add_custom_command(TARGET ${CLIENT_BINARY} POST_BUILD
        COMMAND ${HAIKU_XRES} -o $<TARGET_FILE:${CLIENT_BINARY}> ${HAIKU_RSRC}
        COMMAND ${HAIKU_MIMESET} -f $<TARGET_FILE:${CLIENT_BINARY}>)
endfunction()
