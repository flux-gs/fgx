# test fdmquiet: a line is written to the console while fdm(8)'s panel is up
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin:/testbin; export PATH
n=0
until wsfake key 'x^U' 2>/dev/null
do
	n=`expr $n + 1`
	[ $n -gt 60 ] && exit 1
	sleep 1
done
echo a line from a daemon >/dev/console
# the manifest types a name and a password; then Console Login
sleep 28
wsfake click 520 504
sleep 10
echo FDMQUIETDONE >/dev/console
