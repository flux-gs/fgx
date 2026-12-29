# Watches test fdm's console line from beside it, as root.  The manifest types
# the first name and password on the keyboard; wsfake(1) is the hand after that.
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin:/testbin; export PATH
# whose a running program is, or nobody's
cat >/tmp/whose <<'END'
w=`ps -axu | sed -n "/sed/d;/ $1\$/p" | sed 's/ .*//'`
[ "$w" ] || w=nobody
echo $w
END
n=0
until who | grep '^fgx' >/dev/null
do
	n=`expr $n + 1`
	if [ $n -gt 60 ]
	then
		echo FDM nobody logged in >/dev/console
		exit 1
	fi
	sleep 2
done
echo 1 in: `who`
sleep 15				# the workspace is up
echo 2 line: `ls -l /dev/console`
echo 3 workspace: `sh /tmp/whose workspace` server: `sh /tmp/whose windowserver` fdm: `sh /tmp/whose fdm`
wsfake click 1246 226			# the dock's terminal
sleep 12
wsfake key 'echo $USER in $HOME with $SHELL > /tmp/fdmid^M'
sleep 4
echo 3 session: `cat /tmp/fdmid`
wsfake click 1246 482			# Log Out
sleep 15				# init has started the next fdm
echo 4 out: `who | grep -c fgx` `ls -l /dev/console`
echo 5 socket: `ls -l /tmp/.ws`
echo 6 workspace: `sh /tmp/whose workspace` server: `sh /tmp/whose windowserver` fdm: `sh /tmp/whose fdm`
su fgx -c '/testbin/wsfake key x'
echo 7 another user at the panel: $?
wsfake key 'x^U'
echo 7 root at the panel: $?
# a password that is not the name's; then root's own, on a line not secure
wsfake key 'fgx^Mnothis^M'
sleep 4
wsfake key '^I^Uroot^Mfgx^M'
sleep 4
echo 8 refused: `who | grep -c console` logged in, fdm: `sh /tmp/whose fdm`
# the console is a shell's again
sed 's,/usr/libexec/fdm,/bin/sh        ,' /etc/ttys >/tmp/fdm.ttys
cp /tmp/fdm.ttys /etc/ttys
kill -1 1
sleep 8
echo 9 after: fdm: `sh /tmp/whose fdm` server: `sh /tmp/whose windowserver` `last | sed 3q | tr '\012' ';'`
echo 9 line: `ls -l /dev/console`
cat /tmp/fdm.out >/dev/console
echo FDMDONE >/dev/console
