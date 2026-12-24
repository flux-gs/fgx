cmake_minimum_required(VERSION 3.15)

include(proj.conf)

find_package(bouffalo_sdk REQUIRED HINTS $ENV{BL_SDK_BASE})

# 28 KB of stack in place of the SDK's 4: a frame of MP3 takes 17, and the
# interrupts run on it too.  check_firmware.sh looks at what came of this.
get_property(ld_in GLOBAL PROPERTY LINKER_SCRIPT_IN)
file(READ ${ld_in} ld)
string(REPLACE ". = . + 0x1000;" ". = . + 0x7000;" ld "${ld}")
# The world of things runs from RAM: it is 50 KB, and the processor's cache of the
# flash is 32.
string(REPLACE "*(.tcm_code*)" "*(.tcm_code*)
        *cp[A-Z]*.c.o*(.text*)
        *chipmunk.c.o*(.text*)
        *phys.c.o*(.text*)
        *mp3.c.o*(.text*)
        *libm*.a:*(.text*)
        *memcpy*.o*(.text*)
        *memset*.o*(.text*)" ld "${ld}")
file(WRITE ${CMAKE_BINARY_DIR}/cardmcu.ld.in "${ld}")
sdk_set_linker_script_macro(${CMAKE_BINARY_DIR}/cardmcu.ld.in)

sdk_add_include_directories(. ../core ../monocypher)
target_sources(app PRIVATE
    board_overlay.c
    update_io.c
    ../core/aes.c
    ../core/cardlink.c
    ../core/cardmcu.c
    ../core/gowin.c
    ../core/mp3.c
    ../core/phys.c
    ../core/seal.c
    ../core/sha.c
    ../core/update.c
    ../monocypher/monocypher.c
    ../monocypher/monocypher-ed25519.c
)
# The world of things: Chipmunk, as chipmunk/config.h has it.
file(GLOB chipmunk ../chipmunk/*.c)
target_sources(app PRIVATE ${chipmunk})
sdk_add_include_directories(../chipmunk/include ../minimp3)
set_source_files_properties(../core/mp3.c PROPERTIES COMPILE_FLAGS
    "-w -O3 -ffp-contract=off -fbuiltin -fno-math-errno")
set_source_files_properties(${chipmunk} ../core/phys.c PROPERTIES COMPILE_FLAGS
    "-include ${CMAKE_CURRENT_SOURCE_DIR}/../chipmunk/config.h -w -O3 -ffp-contract=off -fbuiltin -fno-math-errno")
sdk_set_main_file(main.c)

project(cardmcu)
