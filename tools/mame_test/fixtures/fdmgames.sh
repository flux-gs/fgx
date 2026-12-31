# The hand on the games' buttons of fdm(8)'s panel for test fdmgames, as root from
# rc.local, and what is seen beside it.  The manifest types the RETURN that a game
# with an error waits for.
PATH=/bin:/usr/bin:/sbin:/usr/fgx/bin:/testbin; export PATH
cat >/tmp/panel <<'END'
n=0
until wsfake key 'x^U' 2>/dev/null
do
	n=`expr $n + 1`
	if [ $n -gt 90 ]
	then
		echo FDMGAMES no panel >/dev/console
		exit 1
	fi
	sleep 1
done
sleep 2
END
sh /tmp/panel || exit 1
wsfake click 520 479			# Alpha
sleep 4
echo 1 fdm `ps -ax | grep -c 'fdm$'` server `ps -ax | grep -c '[w]indowserver'` `cat /tmp/alpha.out | sed 1q`
echo 2 `sed -n 2p /tmp/alpha.out`
echo 3 `sed -n 3p /tmp/alpha.out`
echo 4 `sed -n 4p /tmp/alpha.out`
sh /tmp/panel || exit 1
echo 5 panel again: fdm `ps -ax | grep -c 'fdm$'` logged in `who | grep -c console` `ls -l /dev/console`
wsfake click 640 479			# Beta, which ends with an error
sleep 15
echo 6 the error stays: fdm `ps -ax | grep -c 'fdm$'` kept `cat /tmp/play.*`
sh /tmp/panel || exit 1
echo 7 panel again: fdm `ps -ax | grep -c 'fdm$'` left `ls /tmp | grep -c play`
# an /etc/passwd with somebody else at the number: the panel says so and stays
cp /etc/passwd /tmp/pw
sed 's/^games:/arcade:/' /tmp/pw >/etc/passwd
rm -f /tmp/alpha.out
wsfake click 520 479
sleep 3
echo 8 somebody else: fdm `ps -ax | grep -c 'fdm$'`
# and with nobody there: the game is that number all the same
sed '/^games:/d' /tmp/pw >/etc/passwd
wsfake click 520 479
sleep 5
echo 8 no name: fdm `ps -ax | grep -c 'fdm$'` `sed 1q /tmp/alpha.out` `ls -l /home/games/saved`
cp /tmp/pw /etc/passwd
sh /tmp/panel || exit 1
# by name, and by a name that is none
echo 9 `play | tr '\011\012' ':;'`
play delta 2>&1 | sed -n 2,3p
echo FDMGAMESDONE
CR=`echo x | tr x '\015'`
sed "s/\$/$CR/" /tmp/fdmgames.out >/dev/console
