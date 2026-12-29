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
    ../core/seal.c
    ../core/sha.c
    ../core/update.c
    ../monocypher/monocypher.c
    ../monocypher/monocypher-ed25519.c
)
if(DEFINED ENV{CARDMCU_RADIO})
# make radio: Bluetooth LE listened to, in place of the world of things and of MP3, for
# which there is no room beside it.  Of the SDK's Bluetooth no more than the controller:
# the one with m0 in its name, for no master, cannot scan.
sdk_add_compile_definitions(-DCARDMCU_RADIO)
sdk_add_link_options(-Wl,--wrap=exception_entry -Wl,--wrap=lld_rxdesc_free)
target_sources(app PRIVATE ../core/radio.c radio_io.c)
set(BT ${BL_SDK_BASE}/components/wireless/bluetooth/btblecontroller)
sdk_add_include_directories(${BT}/btble_inc)
sdk_add_static_library(${BT}/lib/libbtblecontroller_bl616_ble1m10s1bredr0.a)
set(RF ${BL_SDK_BASE}/drivers/soc/bl616/phyrf)
sdk_add_include_directories(${RF}/include)
sdk_add_static_library(${RF}/lib-gcc_10.2.0-toolchain_V2.6.1/libbl616_phyrf.a)
else()
target_sources(app PRIVATE ../core/mp3.c ../core/phys.c ../core/pad.c ../core/hidpad.c ../core/padmap.c ../core/usb.c usb_io.c)
# The USB port as a host: CherryUSB's, without its FreeRTOS half.
set(CHERRY ${BL_SDK_BASE}/components/usb/cherryusb)
sdk_add_include_directories(${CHERRY}/common ${CHERRY}/core ${CHERRY}/class/hub
    ${CHERRY}/class/hid ${CHERRY}/class/msc ${CHERRY}/port/ehci)
include(cherryusb_fix.cmake)
target_sources(app PRIVATE ${CMAKE_BINARY_DIR}/usbh_core.c ${CMAKE_BINARY_DIR}/usbh_hub.c
    ${CHERRY}/class/hid/usbh_hid.c ${CHERRY}/class/msc/usbh_msc.c ${CHERRY}/port/ehci/usb_hc_ehci.c
    ${BL_SDK_BASE}/drivers/lhal/src/bflb_usb_v2.c)
# TLS: Mbed TLS, as core/tls_config.h has it.
file(GLOB mbedtls ../mbedtls/library/*.c)
target_sources(app PRIVATE ../core/tls.c co.c co.S ${mbedtls})
set_source_files_properties(../core/tls.c ${mbedtls} PROPERTIES COMPILE_FLAGS
    "-I${CMAKE_CURRENT_SOURCE_DIR}/../mbedtls/include -I${CMAKE_CURRENT_SOURCE_DIR}/../mbedtls/library -DMBEDTLS_CONFIG_FILE='\"tls_config.h\"' -w -Os")
# The world of things: Chipmunk, as chipmunk/config.h has it.
file(GLOB chipmunk ../chipmunk/*.c)
target_sources(app PRIVATE ${chipmunk})
sdk_add_include_directories(../chipmunk/include ../minimp3)
set_source_files_properties(../core/mp3.c PROPERTIES COMPILE_FLAGS
    "-include ${CMAKE_CURRENT_SOURCE_DIR}/mp3_far.h -w -O3 -ffp-contract=off -fbuiltin -fno-math-errno")
set_source_files_properties(${chipmunk} ../core/phys.c PROPERTIES COMPILE_FLAGS
    "-include ${CMAKE_CURRENT_SOURCE_DIR}/../chipmunk/config.h -w -O3 -ffp-contract=off -fbuiltin -fno-math-errno")
endif()
sdk_set_main_file(main.c)

project(cardmcu)
