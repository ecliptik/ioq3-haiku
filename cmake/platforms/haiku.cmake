# Haiku specific settings

if(NOT HAIKU)
    return()
endif()

# The data directory in the installation location the binaries are in,
# e.g. /boot/system/data/ioquake3 (see Sys_HaikuDataPath)
add_compile_definitions(HAIKU_DATA_DIRECTORY="${CLIENT_NAME}")
