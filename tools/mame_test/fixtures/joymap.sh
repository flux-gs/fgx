# test joymap: MAME's card has a gamepad that is no Sony's, plugged in 12 seconds after
# the port was asked for: maps from /etc/joy.map, and the card's own
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin; export PATH
echo '# nothing' >/etc/joy.map
echo 'this is no map' >>/etc/joy.map
# A and B the other way about, the stick upside down and across from the cross
echo '2dc8:5112,Lite,a:b0,b:b1,lefty:a0~,-leftx:h0.8,righttrigger:a4,dpleft:h0.8,platform:Linux,' >>/etc/joy.map
echo '03000000c82d00001251000000000000,Lite,a:b9,platform:Windows,' >>/etc/joy.map
cardusb -m; echo JM status $?
cardusb -s
joytest -l -t 18 2 >/tmp/own 2>&1
grep -v '^joy1: not' /tmp/own | sed 's/^/MAP /'
rm /etc/joy.map
cardusb -m; echo JM without $?
joytest -m 1 </dev/null 2>&1 | sed 's/^/JM /'
# a DualSense's: its circle is cross, and it has no other button but L2
echo '054c:0ce6,PS5,a:b2,lefttrigger:a3,platform:Linux,' >/etc/joy.map
cardusb -s
joytest -l -t 9 1 >/tmp/own 2>&1
grep +  /tmp/own | sed 's/^/PS /'
rm /etc/joy.map
cardusb -s
joytest -l -t 18 2 >/tmp/own 2>&1
grep -v '^joy1: not' /tmp/own | sed 's/^/OWN /'
echo JMDONE
