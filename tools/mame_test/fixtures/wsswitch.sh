# a terminal in the workspace that goes on while another console is shown
cat > /tmp/lines <<'X'
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do echo line $i; sleep 1; done
echo WS counted to $i > /tmp/ended
X
(sleep 14
 wsfake click 1246 226			# the dock's terminal
 sleep 9
 wsfake key 'sh /tmp/lines^M'
 sleep 18				# the other console is shown still
 cat /tmp/ended > /tmp/seen
 sleep 12				# and now the workspace again
 wsfake click 1246 482			# Log Out
) > /dev/null 2>&1 &
workspace
echo WS out $?
cat /tmp/seen
echo WSDONE
