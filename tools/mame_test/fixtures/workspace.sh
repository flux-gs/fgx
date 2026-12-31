# the window system, by a hand that is not there
(sleep 20
 wsfake click 1246 226			# the dock's terminal
 sleep 12
 wsfake key 'echo WS typed in a $TERM > /tmp/wsok^M'
 sleep 3
 wsfake key '(echo > /dev/tty) && echo WS has a terminal >> /tmp/wsok^M'
 sleep 2
 wsfake drag 400 48 600 300		# by its title
 wsfake click 1246 34			# Info, over it
 sleep 2
 wsfake key 'nobody has this'
 wsfake click 400 600			# the terminal again
 sleep 1
 wsfake key 'echo WS still here >> /tmp/wsok^M'
 sleep 3
 wsfake key 'clear^M'
 sleep 2
 wsfake key 'echo pastedword^M'
 sleep 3
 wsfake click 370 336 click 370 336	# two clicks: the word
 sleep 1
 wsfake key 'echo WS '
 wsfake down 20 52 up 20 52 click 110 53	# Edit, Paste
 sleep 2
 wsfake key ' >> /tmp/wsok^M'
 sleep 2
 wsfake drag 700 700 600 500		# smaller, by its foot
 sleep 3
 wsfake key 'echo WS smaller >> /tmp/wsok^M'
 sleep 3
 wsfake key 'echo WS a long line >> /tmp/wsok # longer than one message to a window, longer than one message to a window, longer than one message to a window, longer than one message to a window, longer than one message to a window^M'
 sleep 3
 wsfake click 1246 482) &		# Log Out
workspace $1
echo WS out $?
cat /tmp/wsok
ls /tmp/.ws
echo WSDONE
