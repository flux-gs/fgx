# ssh from this machine to itself: both ends of the port, one card
mkdir /root/.ssh; chmod 700 /root/.ssh
ssh-keygen -t ed25519 -f /root/.ssh/id_ed25519 >/dev/null
cp /root/.ssh/id_ed25519.pub /root/.ssh/authorized_keys
ssh -y root@localhost 'echo SL over; exit 3'
echo SL status $?
ssh -t root@localhost 'tty; stty size' </dev/console
cat /bin/ls | ssh root@localhost 'cat > /tmp/ls2; cat /tmp/ls2' > /tmp/ls3
cmp /bin/ls /tmp/ls3 && echo SL same
tail -4 /usr/adm/messages; ls -l /tmp
echo SLDONE
