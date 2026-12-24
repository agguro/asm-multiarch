cmake_minimum_required(VERSION 3.16)
project(hello LANGUAGES NONE)
find_program(GAS as)
find_program(BINUTILS_LD ld)
if(NOT GAS OR NOT BINUTILS_LD)
    message(FATAL_ERROR "GNU as and ld are required")
endif()
set(LOADER "/lib64/ld-linux-x86-64.so.2" CACHE FILEPATH "Linux AMD64 ELF loader")
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(AS_MODE -g)
elseif(CMAKE_BUILD_TYPE STREQUAL "Release")
    set(LD_MODE -s)
else()
    message(FATAL_ERROR "Select Debug or Release")
endif()
add_custom_command(OUTPUT main.o
    COMMAND "${GAS}" --64 --fatal-warnings --noexecstack ${AS_MODE}
            -o main.o "${CMAKE_CURRENT_SOURCE_DIR}/main.s"
    DEPENDS main.s CMakeLists.txt VERBATIM)
add_custom_command(OUTPUT hello
    COMMAND "${BINUTILS_LD}" -pie --dynamic-linker "${LOADER}" -z text
            -z noexecstack -z defs ${LD_MODE} -o hello main.o
    DEPENDS main.o VERBATIM)
add_custom_target(greeting ALL DEPENDS hello)
