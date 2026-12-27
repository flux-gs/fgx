# a window that comes to the front while its program is stopped
HOME=/tmp; export HOME
(sleep 14
 term -e /bin/sh -c 'ls -l /bin | sed 22q; sleep 100' &
 a=$!
 sleep 6
 wsfake move 1240 700
 sleep 6
 term &
 sleep 8
 test "$1" = run || kill -STOP $a
 wsfake click 300 48
 sleep 6
 kill -CONT $a
 sleep 1
 wsfake click 1246 482) &
workspace
echo WS out $?
echo WSDONE
