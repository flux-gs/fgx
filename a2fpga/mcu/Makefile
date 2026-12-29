# The portable core, its tests and the Mac/Linux program.  The BL616 firmware
# has its own Makefile, in bl616/.  Nothing here flashes anything.
CFLAGS  ?= -O2
WARN     = -Wall -Wextra -Wpedantic -Wshadow
SAN      = -g -O1 -fsanitize=address,undefined -fno-sanitize-recover=all
CORE     = $(filter-out core/phys.c core/mp3.c core/tls.c,$(wildcard core/*.c))
HDR      = $(wildcard core/*.h monocypher/*.h)
MONO     = monocypher/monocypher.c monocypher/monocypher-ed25519.c
INC      = -Icore -Imonocypher
B        = build
PHYS = test/test_phys.c core/phys.c core/phys.h core/cardmcu.h chipmunk/config.h $(wildcard chipmunk/*.c)

all: $(B)/cardmcud $(B)/test_core

# TLS, with Mbed TLS, whose own code is not held to our warnings.
TLSINC = $(INC) -Imbedtls/include -Imbedtls/library '-DMBEDTLS_CONFIG_FILE="tls_config.h"'
TLSHDR = core/tls_config.h core/tls_tick.h
MBSRC  = $(notdir $(wildcard mbedtls/library/*.c))
MB     = $(MBSRC:%.c=$(B)/mb/%.o)
MBSAN  = $(MBSRC:%.c=$(B)/mbsan/%.o)
TLS    = core/tls.c host/co_thread.c
$(B)/mb/%.o: mbedtls/library/%.c $(TLSHDR)
	@mkdir -p $(@D)
	$(CC) -std=gnu99 -w $(CFLAGS) $(TLSINC) -c -o $@ $<
$(B)/mbsan/%.o: mbedtls/library/%.c $(TLSHDR)
	@mkdir -p $(@D)
	$(CC) -std=gnu99 -w $(SAN) $(TLSINC) -c -o $@ $<

$(B)/cardmcud: host/cardmcud.c $(TLS) $(CORE) $(MONO) $(HDR) $(MB) | $(B)
	$(CC) -std=gnu99 $(WARN) $(CFLAGS) $(TLSINC) -o $@ host/cardmcud.c $(TLS) $(CORE) $(MONO) $(MB) -lpthread

$(B)/test_core: test/test_core.c test/helpers.h $(CORE) $(MONO) $(HDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(CFLAGS) $(INC) -o $@ test/test_core.c $(CORE) $(MONO)

$(B)/test_core_san: test/test_core.c test/helpers.h $(CORE) $(MONO) $(HDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(INC) -o $@ test/test_core.c $(CORE) $(MONO)

# The core and its test, all as C++, for MAME's sake.
$(B)/test_core_cxx: test/test_core.c test/helpers.h $(CORE) $(MONO) $(HDR) | $(B)
	$(CXX) -x c++ -std=c++17 $(WARN) $(SAN) $(INC) -o $@ test/test_core.c $(CORE) $(MONO)

$(B)/test_two: test/test_two.c test/helpers.h test/vectors.h $(CORE) $(MONO) $(HDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(CFLAGS) $(INC) -o $@ test/test_two.c $(CORE) $(MONO)

$(B)/test_two_san: test/test_two.c test/helpers.h test/vectors.h $(CORE) $(MONO) $(HDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(INC) -o $@ test/test_two.c $(CORE) $(MONO)

$(B)/test_two_cxx: test/test_two.c test/helpers.h test/vectors.h $(CORE) $(MONO) $(HDR) | $(B)
	$(CXX) -x c++ -std=c++17 $(WARN) $(SAN) $(INC) -o $@ test/test_two.c $(CORE) $(MONO)

UPD = test/test_update.c test/helpers.h test/fpga_model.h $(CORE) $(MONO) $(HDR)
UPDSRC = test/test_update.c $(CORE) $(MONO)
$(B)/test_update: $(UPD) | $(B)
	$(CC) -std=gnu99 $(WARN) -Wno-unused-function $(CFLAGS) $(INC) -o $@ $(UPDSRC)

# With a flash so small that the power can be cut at every step.
$(B)/test_cuts: $(UPD) | $(B)
	$(CC) -std=gnu99 $(WARN) -Wno-unused-function $(CFLAGS) $(INC) -DUPDATE_BLOCKS=1 -o $@ $(UPDSRC)

$(B)/test_update_san: $(UPD) | $(B)
	$(CC) -std=gnu99 $(WARN) -Wno-unused-function $(SAN) $(INC) -o $@ $(UPDSRC)

$(B)/test_update_cxx: $(UPD) | $(B)
	$(CXX) -x c++ -std=c++17 $(WARN) -Wno-unused-function $(SAN) $(INC) -o $@ $(UPDSRC)

$(B)/cardmcud_san: host/cardmcud.c $(TLS) $(CORE) $(MONO) $(HDR) $(MBSAN) | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(TLSINC) -o $@ host/cardmcud.c $(TLS) $(CORE) $(MONO) $(MBSAN) -lpthread

# Whose memory it is: TLS and the world of things.
$(B)/test_tls_san: test/test_tls.c $(TLS) $(PHYS) $(HDR) $(MBSAN) | $(B)
	$(CC) -std=gnu99 -w $(SAN) -include chipmunk/config.h $(TLSINC) -Ichipmunk/include -o $@ \
	    test/test_tls.c $(TLS) $(filter-out test/%,$(filter %.c,$(PHYS))) $(MBSAN) -lm -lpthread

$(B):
	mkdir -p $@

# The world of things, with Chipmunk, whose own code is not held to our warnings.
PHYSINC = $(INC) -Ichipmunk/include
$(B)/test_phys: $(PHYS) | $(B)
	$(CC) -std=gnu99 -w $(CFLAGS) -include chipmunk/config.h $(PHYSINC) -o $@ $(filter %.c,$(PHYS)) -lm

$(B)/test_phys_san: $(PHYS) | $(B)
	$(CC) -std=gnu99 -w $(SAN) -include chipmunk/config.h $(PHYSINC) -o $@ $(filter %.c,$(PHYS)) -lm

# MP3, with minimp3, likewise.
MP3 = test/test_mp3.c core/mp3.c core/mp3.h core/cardmcu.h minimp3/minimp3.h
$(B)/test_mp3: $(MP3) | $(B)
	$(CC) -std=gnu99 -w $(CFLAGS) -ffp-contract=off $(INC) -Iminimp3 -o $@ $(filter %.c,$(MP3))

$(B)/test_mp3_san: $(MP3) | $(B)
	$(CC) -std=gnu99 -w $(SAN) -ffp-contract=off $(INC) -Iminimp3 -o $@ $(filter %.c,$(MP3))

# Who is heard of Bluetooth.
$(B)/test_radio_san: test/test_radio.c core/radio.c core/radio.h core/cardmcu.h | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(INC) -o $@ test/test_radio.c core/radio.c

# What is plugged in.
PAD = core/pad.c core/hidpad.c core/padmap.c
PADHDR = core/pad.h core/hidpad.h core/cardmcu.h
$(B)/test_usb_san: test/test_usb.c core/usb.c core/usb.h $(PAD) $(PADHDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(INC) -o $@ test/test_usb.c core/usb.c $(PAD)

# Game controllers.
$(B)/test_pad_san: test/test_pad.c $(PAD) $(PADHDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(INC) -o $@ test/test_pad.c $(PAD)

$(B)/test_hidpad_san: test/test_hidpad.c $(PAD) $(PADHDR) | $(B)
	$(CC) -std=gnu99 $(WARN) $(SAN) $(INC) -o $@ test/test_hidpad.c $(PAD)

T = test_tls_san test_pad_san test_hidpad_san test_usb_san test_radio_san test_mp3 test_mp3_san test_phys test_phys_san test_core test_core_san test_core_cxx test_two test_two_san test_two_cxx \
	test_update test_cuts test_update_san test_update_cxx
# None needs another, so "make -j8 test" runs eight at a time.
test: $(addprefix run-,$(T)) run-host run-tls
run-test_%: $(B)/test_%
	$<
run-host: $(B)/cardmcud_san
	python3 test/test_host.py $<
run-tls: $(B)/cardmcud_san
	python3 test/test_tls.py $<

# RFC 6070's 16,777,216 rounds and RFC 7748's 1,000,000 iterations: minutes.
test-slow: $(B)/test_core $(B)/test_two
	$(B)/test_core slow
	$(B)/test_two slow

speed: $(B)/test_core
	$(B)/test_core speed

# The core as one file, for MAME's model of the card to include.
MAME = ../emulation/mame/overlay/src/devices/bus/a2bus/a2fpga_mcu.ipp
MAMEHDR = $(addprefix monocypher/,monocypher.h monocypher-ed25519.h) \
	$(addprefix core/,sha.h aes.h cardmcu.h seal.h gowin.h update.h)
MAMESRC = $(addprefix core/,sha.c aes.c seal.c update.c cardmcu.c)
MONOMACROS = FOR_T FOR COPY ZERO WIPE_CTX WIPE_BUFFER MIN MAX
MAMEPHYS = $(dir $(MAME))a2fpga_phys.ipp
MAMEMP3 = $(dir $(MAME))a2fpga_mp3.ipp
MAMERADIO = $(dir $(MAME))a2fpga_radio.ipp
MAMEUSB = $(dir $(MAME))a2fpga_usb.ipp
mame: $(MAME) $(MAMEPHYS) $(MAMEMP3) $(MAMERADIO) $(MAMEUSB)
$(MAMERADIO): core/radio.h core/radio.c Makefile
	(echo '// Made from mcu/core/radio.c by "make mame" in mcu/.'; echo '// Do not edit.'; \
	 echo 'namespace a2fpga_radio {'; grep -hv '^#include "' core/radio.h core/radio.c; \
	 echo '}') > $@
USBPARTS = core/hidpad.h core/pad.h core/usb.h core/hidpad.c core/padmap.c core/pad.c core/usb.c
$(MAMEUSB): $(USBPARTS) Makefile
	(echo '// Made from mcu/core/usb.c, pad.c, hidpad.c and padmap.c by "make mame" in mcu/.'; echo '// Do not edit.'; \
	 echo 'namespace a2fpga_usb {'; grep -hv '^#include "' $(USBPARTS); \
	 echo '}'; \
	 cat $(USBPARTS) | \
	 sed -n 's/^[ 	]*#[ 	]*define[ 	]*\([A-Za-z_][A-Za-z_0-9]*\).*/#undef \1/p' | sort -u) > $@
$(MAMEMP3): $(MP3) Makefile
	(echo '// Made from mcu/core/mp3.c and mcu/minimp3 by "make mame" in mcu/.'; \
	 echo '// Do not edit.'; echo '#pragma STDC FP_CONTRACT OFF'; \
	 for h in stddef stdint stdlib string; do echo "#include <$$h.h>"; done; \
	 echo '#pragma GCC diagnostic push'; echo '#pragma GCC diagnostic ignored "-Wundef"'; \
	 echo 'namespace a2fpga_mp3 {'; grep -hv '^#include "' core/mp3.h; \
	 sed -n '/^#define MINIMP3_/p' core/mp3.c; cat minimp3/minimp3.h; \
	 grep -hv '^#include "\|^#define MINIMP3_' core/mp3.c; \
	 echo '}'; echo '#pragma GCC diagnostic pop'; \
	 cat minimp3/minimp3.h core/mp3.c | grep -v MP3_BLOCK | \
	 sed -n 's/^[ 	]*#[ 	]*define[ 	]*\([A-Za-z_][A-Za-z_0-9]*\).*/#undef \1/p' | sort -u) > $@
# Its names are common ones, so it is a namespace.
$(MAMEPHYS): $(PHYS) chipmunk/onefile.py Makefile
	(echo '// Made from mcu/core/phys.c and mcu/chipmunk by "make mame" in mcu/.'; \
	 echo '// Do not edit.'; echo '#pragma STDC FP_CONTRACT OFF'; \
	 for h in math setjmp stdarg stdint stdio stdlib string; do echo "#include <$$h.h>"; done; \
	 echo '#pragma GCC diagnostic push'; echo '#pragma GCC diagnostic ignored "-Wundef"'; \
	 echo 'namespace a2fpga_phys {'; python3 chipmunk/onefile.py; \
	 grep -hv '^#include "' core/phys.h core/phys.c; \
	 echo '}'; echo '#pragma GCC diagnostic pop'; \
	 cat chipmunk/*.c chipmunk/*.h chipmunk/include/chipmunk/*.h core/phys.c | \
	 sed -n 's/^[ 	]*#[ 	]*define[ 	]*\([A-Za-z_][A-Za-z_0-9]*\).*/#undef \1/p' | sort -u) > $@
$(MAME): $(MAMEHDR) $(MONO) $(MAMESRC) Makefile
	(echo '// Made from mcu/core and mcu/monocypher by "make mame" in mcu/.'; \
	 echo '// Do not edit.'; \
	 grep -hv '^#include "' $(MAMEHDR); \
	 for f in $(MONO); do grep -hv '^#include "' $$f; \
	     printf '#undef %s\n' $(MONOMACROS); done; \
	 grep -hv '^#include "' $(MAMESRC)) > $@

clean:
	rm -rf $(B)

.PHONY: all mame test run-host run-tls test-slow speed clean
