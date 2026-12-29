# Test fdmreboot, from its rc.local.  The first boot restarts the machine and
# leaves the card's lock behind, as switching the power off does; the second
# says whether fdm's panel is there.
#
# reboot(8) tells the panel's window server to end, and it takes its lock with
# it; so the lock is made here once the server has gone, empty, which is what a
# file that did not reach the disk is after fsck.  card_lock() takes a lock it
# cannot read for one that is being made.
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin:/testbin; export PATH
# Not before fdm has its server and is its first program: the server ends with
# the first one that came to it.
n=0
until ps -ax | grep windowserver | grep -v grep >/dev/null
do
	n=`expr $n + 1`
	[ $n -gt 20 ] && break
	sleep 2
done
sleep 8
if [ -f /etc/fdmreboot.once ]
then
	wsfake key 'x^U'
	echo FDMREBOOT the panel after the second boot: $? >/dev/console
	exit 0
fi
>/etc/fdmreboot.once
trap '' 1 15
/sbin/reboot -q -l &
while ps -ax | grep windowserver | grep -v grep >/dev/null
do
	:
done
>/tmp/LCK..card
sync
