# cardmcu.c on this machine, against the code of the card's microcontroller: MCU
# is the mcu directory of the card's firmware.
MCU	?= ../../../../a2fpga/mcu
TOP	 = ../../../..
CFLAGS	 = -g -O1 -fsanitize=address,undefined -fno-sanitize-recover=all

test: host
	./host

host: host.c ../cardmcu.c $(TOP)/toolchain/include/crypto/cryptodev.h \
    $(TOP)/toolchain/include/sys/joystick.h $(wildcard $(MCU)/core/*.[ch])
	$(CC) $(CFLAGS) -std=gnu89 -w -c -idirafter $(TOP)/toolchain/include \
	    -o cardmcu.o ../cardmcu.c
	$(CC) $(CFLAGS) -std=gnu99 -Wall -Wextra -Wno-sign-compare \
	    -I$(MCU)/core -I$(MCU)/monocypher -idirafter $(TOP)/toolchain/include \
	    -o host host.c cardmcu.o \
	    $(filter-out %/phys.c %/mp3.c,$(wildcard $(MCU)/core/*.c)) $(MCU)/monocypher/*.c

clean:
	rm -f host cardmcu.o
	rm -rf host.dSYM
