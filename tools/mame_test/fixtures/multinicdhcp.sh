# multinicdhcp.json's workload: the SECOND card on a real network.  wz0 is moved
# off the LAN first, to a network nothing is on, so the lease and the echo that
# follow are wz1's alone.  The lease file is wz0's from boot: without it gone,
# dhclient would ask for wz0's address again, for wz1.
ifconfig wz0 inet 10.77.0.1 netmask 255.255.255.0
rm -f /etc/dhcp.lease
dhclient wz1
ifconfig wz1
ping `sed -n 2p /etc/dhcp.lease` 2
