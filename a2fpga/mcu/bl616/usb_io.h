/* usb_io.h -- the BL616's USB port as a host, for core/usb.c.
 * SPDX-License-Identifier: MIT */
#ifndef USB_IO_H
#define USB_IO_H
int usb_io_start(void);         /* 0: it is a host now, or was one already */
void usb_io_stop(void);         /* for good: nothing writes to memory any more */
void usb_io_work(void);         /* from the main loop, whenever there is nothing else to do */
#endif
