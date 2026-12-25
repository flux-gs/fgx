/*
 * mp3_far.h -- where core/mp3.c's first store is on the BL616: in the 64 KB that the
 * SDK's linker script keeps for the radio's buffers, and we have none.  The script gives
 * the address that passes by the cache; the same memory with it is 0x40000000 on.
 * SPDX-License-Identifier: MIT
 */
#define MP3_FAR_SECTION         __attribute__((section(".wifi_ram"), aligned(32)))
#define MP3_FAR(p)              ((uint8_t *)((uintptr_t)(p) | 0x40000000u))
