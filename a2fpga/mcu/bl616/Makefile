# The BL616 firmware.  BL_SDK_BASE must name a bouffalo_sdk v2.3.27.
#
# This builds a file and does no more.  See ../README.md before thinking of
# putting it on a board.

SDK_DEMO_PATH := $(abspath .)
ifndef BL_SDK_BASE
$(error BL_SDK_BASE must name a bouffalo_sdk v2.3.27)
endif
export BL_SDK_BASE

CHIP  ?= bl616
BOARD ?= bl616dk
# The SDK's crash dump can write to the flash.
CONFIG_COREDUMP := n

include $(BL_SDK_BASE)/project.build

# The SDK's own targets that write to the chip, taken away.  Make says it is
# overriding them; that is meant.
flash ram efuse whole:
	@echo 'Refused: this chip is the board'"'"'s only USB programmer, and the SDK'
	@echo 'would write over it at address 0.  See ../README.md.'
	@exit 1

# make firmware: build, then see that what came of it can write nothing it must not:
# check_firmware.sh.
.PHONY: firmware
firmware:
	@$(MAKE)
	@sh check_firmware.sh $(CROSS_COMPILE) build/build_out/cardmcu_bl616

# The same with the radio in place of MP3 and of the world of things, as
# cardmcu_bl616-radio.bin.  CMake looks at CARDMCU_RADIO once for a build directory, so
# neither program is ever built in the other's.
.PHONY: radio
radio:
	@rm -rf build
	@CARDMCU_RADIO=1 $(MAKE) firmware
	@cp build/build_out/cardmcu_bl616.bin cardmcu_bl616-radio.bin
	@rm -rf build
