# A program that wants the card, started in a window of the workspace, by a
# hand that is not there: test needconsole.  The windows are where the server
# puts them: the terminal's top left, and the note in the middle.
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin:/testbin; export PATH
N=/usr/libexec/needconsole
# how many of a program are running
echo 'ps -ax | grep -c "$1"' >/tmp/count
$N x
echo 0 at the console: $? >/tmp/nc.out
WORKSPACE=1 $N x
echo 0 no server: $? >>/tmp/nc.out
(sleep 20
 wsfake click 1246 226			# the dock's terminal
 sleep 12
 wsfake key 'echo $WORKSPACE >/tmp/nc.env^M'
 sleep 2
 wsfake key 'cardtiles 2>/tmp/nc.err; echo $? >/tmp/nc.rc^M'
 sleep 6
 echo 1 in a window: `cat /tmp/nc.err`, status `cat /tmp/nc.rc`, notes `sh /tmp/count '[n]eedconsole'`, cardtiles `sh /tmp/count '[c]ardtiles$'`
 echo 1 WORKSPACE is the workspace: `ps -ax | grep '[w]orkspace$' | sed 's/^ *\([0-9]*\).*/\1/' | cmp -s - /tmp/nc.env; echo $?`
 $N x
 echo 2 not of the session: $? notes `sh /tmp/count '[n]eedconsole'`
 wsfake key '^M'			# the note has the keys: RETURN
 sleep 3
 echo 3 RETURN: notes `sh /tmp/count '[n]eedconsole'`
 wsfake click 200 300			# the terminal again
 sleep 2
 wsfake key 'term -e cardtiles^M'	# as Files starts one: in a terminal of its own,
 sleep 10				# which goes when the program has ended
 echo 4 its terminal gone: terms `sh /tmp/count ' [t]erm'` notes `sh /tmp/count '[n]eedconsole'`
 wsfake click 804 384			# OK
 sleep 3
 echo 5 OK: notes `sh /tmp/count '[n]eedconsole'`
 wsfake click 1246 482) >>/tmp/nc.out 2>&1 &	# Log Out
workspace
echo NC out $?
cat /tmp/nc.out
echo NEEDCONSOLEDONE
