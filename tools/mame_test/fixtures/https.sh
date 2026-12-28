# https.sh -- wget(1) with http and https, for tools/mame_test/https.sh.
G=`sed -n 2p /etc/dhcp.lease`
echo "$G fgx.test bad.test" >> /etc/hosts
date
cd /tmp
S=https://fgx.test:8443
for f in plain/10 plain/100000 chunked/70000 bare/30000
do
	n=`basename $f`
	rm -f $n
	wget -q $S/$f
	echo "HT got $f RC=$?"
	set `grep "^$f " /etc/ssl/sums` `sum $n`
	if [ "$2" -eq "$4" -a "$3" -eq "$5" ]
	then echo "HT $f good"
	else echo "HT BAD: $*"
	fi
done
wget -q -O - $S/plain/10 | wc -c
echo HT refused:
echo old > cut
wget -O cut $S/cut/50000; echo "HT cut RC=$?"; cat cut
wget https://bad.test:8443/plain/10; echo "HT name RC=$?"
wget $S/none; echo "HT none RC=$?"
wget -O a http://fgx.test:8480/to-https/x; echo "HT up RC=$?"
wget -O a $S/moved/plain/10; echo "HT moved RC=$?"
wget -q -O b $S/chunked/70000 &
sleep 2
wget -O a $S/plain/10; echo "HT waited RC=$?"
wait; set `sum b`; echo "HT both $1"; rm b
mv /etc/ssl/roots /etc/ssl/r
wget -O a $S/plain/10; echo "HT rootless RC=$?"
wget -k -O a $S/plain/10; echo "HT unchecked RC=$?"
mv /etc/ssl/r /etc/ssl/roots
wget fgx.test 8480 /plain/10 | grep -c HTTP/1.1
ls /tmp
time wget -q -O /dev/null $S/plain/100000
echo HTDONE
