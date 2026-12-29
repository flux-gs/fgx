# CherryUSB's usbh_core.c of bouffalo_sdk v2.3.27 believes what a device says of itself: it writes
# behind a table when there are more endpoints than were announced, reads behind one when there
# are fewer interfaces than were announced, and stops for ever when they are not numbered from 0.
# A device that has more than there is room for it refuses altogether.  This makes the copy that is
# built, in which what does not fit or is not right is left out, and the rest of the device
# works.
#
# Its usbh_hub.c asks a new device three times within some milliseconds who it is, and never
# again.  An Xbox's controller that was plugged in when the card began is deaf for longer.  The
# copy asks usb_io.c whether to try again, and switches off the port of a device that did not
# answer: it would have the address of every new device, and answer for the next.
#
# The SDK stays as it is.  A text that is not found ends the build.

function(fix was is)
    string(FIND "${text}" "${was}" at)
    if(at EQUAL -1)
        message(FATAL_ERROR "CherryUSB is not the one that cherryusb_fix.cmake knows: ${was}")
    endif()
    string(REPLACE "${was}" "${is}" text "${text}")
    set(text "${text}" PARENT_SCOPE)
endfunction()

file(READ ${CHERRY}/core/usbh_core.c text)

fix([=[config_desc.bNumInterfaces = desc->bNumInterfaces;]=]
    [=[config_desc.bNumInterfaces = MIN(desc->bNumInterfaces, CONFIG_USBHOST_MAX_INTERFACES);]=])
fix([=[USB_LOG_ERR("Interface num %d overflow\r\n", cur_iface);
                        return -USB_ERR_NOMEM;]=]
    [=[USB_LOG_WRN("Interface num %d overflow\r\n", cur_iface);
                        break;]=])
fix([=[USB_LOG_ERR("Endpoint num %d overflow\r\n", cur_ep_num);
                        return -USB_ERR_NOMEM;]=]
    [=[USB_LOG_WRN("Endpoint num %d overflow\r\n", cur_ep_num);
                        cur_iface = 0xff;
                        break;]=])
fix([=[USB_LOG_ERR("Interface altsetting num %d overflow\r\n", cur_alt_setting);
                        return -USB_ERR_NOMEM;]=]
    [=[USB_LOG_WRN("Interface altsetting num %d overflow\r\n", cur_alt_setting);
                        cur_iface = 0xff;
                        break;]=])
fix([=[ep_desc = (struct usb_endpoint_descriptor *)p;
]=] [=[ep_desc = (struct usb_endpoint_descriptor *)p;
                    if (cur_iface >= CONFIG_USBHOST_MAX_INTERFACES || cur_ep >= CONFIG_USBHOST_MAX_ENDPOINTS)
                        break;
]=])
fix([=[USB_ASSERT_MSG(intf_desc->bInterfaceNumber == i, "Interface number mismatch, do not support non-standard device\r\n");]=]
    [=[if (intf_desc->bLength == 0 || intf_desc->bInterfaceNumber != i)
            continue;]=])
file(WRITE ${CMAKE_BINARY_DIR}/usbh_core.c "${text}")

file(READ ${CHERRY}/class/hub/usbh_hub.c text)
fix([=[        portchange = port_status.wPortChange;

        /* Second, if port changes, debounces first */]=]
    [=[        portchange = port_status.wPortChange;
        if (usb_io_again(hub, port, portstatus & HUB_PORT_STATUS_CONNECTION, portchange & HUB_PORT_STATUS_C_CONNECTION))
            portchange |= HUB_PORT_STATUS_C_CONNECTION;

        /* Second, if port changes, debounces first */]=])
fix([=[USB_LOG_ERR("Port %u enumerate fail\r\n", child->port);]=]
    [=[USB_LOG_ERR("Port %u enumerate fail\r\n", child->port);
                        if (!hub->is_roothub)
                            usbh_hub_clear_feature(hub, port + 1, HUB_PORT_FEATURE_ENABLE);]=])
file(WRITE ${CMAKE_BINARY_DIR}/usbh_hub.c "${text}")
