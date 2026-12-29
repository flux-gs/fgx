# The hand on the words at the foot of fdm(8)'s panel for test fdmfoot, as root
# from rc.local.  The manifest types a user's name and password on the keyboard
# when the console asks in text, and then exit.  What is seen is kept in
# /etc/fdmfoot.out, since the machine restarts in the middle.
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin:/testbin; export PATH
OUT=/etc/fdmfoot.out
# the panel is up when its server hears root
n=0
until wsfake key 'x^U' 2>/dev/null
do
	n=`expr $n + 1`
	if [ $n -gt 90 ]
	then
		echo FDMFOOT no panel >/dev/console
		exit 1
	fi
	sleep 1
done
sleep 2
if [ -f /etc/fdmfoot.once ]
then
	# the second start: Restart did restart.  Shut Down, twice, and nothing
	# runs after it
	rm -f /etc/fdmfoot.once
	echo 6 restarted: fdm `ps -ax | grep -c 'fdm$'` >>$OUT
	# the window server has the line raw, where a line's end is the writer's
	CR=`echo x | tr x '\015'`
	(cat $OUT; echo FDMFOOTDONE) | sed "s/\$/$CR/" >/dev/console
	sync
	wsfake click 617 450
	sleep 2
	wsfake click 617 450
	sleep 30
	echo FDMFOOT the machine is still running >/dev/console
	exit 1
fi
>$OUT
wsfake click 464 450			# Console Login
sleep 5
echo 1 text: fdm `ps -ax | grep -c 'fdm$'` server `ps -ax | grep -c '[w]indowserver'` getty on the console `ps -ax | grep -c ' co .*getty'` >>$OUT
n=0
until who | grep '^fgx  *console' >/dev/null
do
	n=`expr $n + 1`
	[ $n -gt 60 ] && break
	sleep 1
done
echo 2 in: `who | grep console` >>$OUT
# that login ends, and the panel is init's next command for the line
n=0
until wsfake key 'x^U' 2>/dev/null
do
	n=`expr $n + 1`
	[ $n -gt 60 ] && break
	sleep 1
done
sleep 2
echo 3 panel again: fdm `ps -ax | grep -c 'fdm$'` logged in `who | grep -c console` >>$OUT
wsfake click 546 450			# Restart, once: it asks
sleep 3
echo 4 once: fdm `ps -ax | grep -c 'fdm$'` >>$OUT
wsfake key 'x^U'			# a key: nothing is asked any more
wsfake click 546 450			# so this is once again
sleep 3
echo 5 a key between: fdm `ps -ax | grep -c 'fdm$'` >>$OUT
>/etc/fdmfoot.once
sync
wsfake click 546 450			# twice
