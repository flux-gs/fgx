/*
 * usb_config.h -- how CherryUSB is wanted: a host for keyboards, mice and pads, straight or
 * behind a hub.  The names are its own.
 * SPDX-License-Identifier: MIT
 */
#ifndef CHERRYUSB_CONFIG_H
#define CHERRYUSB_CONFIG_H

int usb_io_printf(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
struct usbh_hub;
/* Is what is plugged in there, and did not answer, to be tried again?  cherryusb_fix.cmake */
int usb_io_again(struct usbh_hub *hub, int port, int there, int change);
#define CONFIG_USB_PRINTF(...)                  usb_io_printf(__VA_ARGS__)
#define CONFIG_USB_DBG_LEVEL                    USB_DBG_INFO

#define CONFIG_USB_ALIGN_SIZE                   4
#define USB_NOCACHE_RAM_SECTION                 __attribute__((section(".noncacheable")))

#define CONFIG_USBHOST_MAX_BUS                  1
#define CONFIG_USBHOST_MAX_RHPORTS              1
#define CONFIG_USBHOST_MAX_EXTHUBS              2       /* seven ports are often two of four */
#define CONFIG_USBHOST_MAX_EHPORTS              7
#define CONFIG_USBHOST_MAX_INTERFACES           6       /* what is over is left out: cherryusb_fix.cmake */
#define CONFIG_USBHOST_MAX_INTF_ALTSETTINGS     2
#define CONFIG_USBHOST_MAX_ENDPOINTS            3       /* one more than any may have */
#define CONFIG_USBHOST_MAX_HID_CLASS            6       /* the last of USB_INPUTS are Xboxes' */
#define CONFIG_USBHOST_MAX_MSC_CLASS            4
#define CONFIG_USBHOST_MSC_TIMEOUT              5000
#define CONFIG_USBHOST_DEV_NAMELEN              12      /* /dev/input5 */
#define CONFIG_USBHOST_PSC_PRIO                 0
#define CONFIG_USBHOST_PSC_STACKSIZE            4096    /* the interrupts run on it too */
#define CONFIG_USBHOST_REQUEST_BUFFER_LEN       1024
#define CONFIG_USBHOST_CONTROL_TRANSFER_TIMEOUT 500
#define CONFIG_USBHOST_MSOS_VENDOR_CODE         0

#define CONFIG_USB_EHCI_HCCR_OFFSET             0
#define CONFIG_USB_EHCI_FRAME_LIST_SIZE         1024
#define CONFIG_USB_EHCI_QH_NUM                  12
#define CONFIG_USB_EHCI_QTD_NUM                 (CONFIG_USB_EHCI_QH_NUM * 3)
#define CONFIG_USB_EHCI_ITD_NUM                 1
#define CONFIG_USB_EHCI_HCOR_RESERVED_DISABLE
#define CONFIG_USB_HS

#define usb_phyaddr2ramaddr(addr)               (addr)
#define usb_ramaddr2phyaddr(addr)               (addr)
#endif
