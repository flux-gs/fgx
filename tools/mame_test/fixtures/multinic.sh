# multinic.json's workload: three Uthernet II cards, wz0, wz1 and wz2, each
# given an address on a network of its own.  An echo to each card's own
# address, then one to a host that is not there on wz1's network, which leaves
# by wz1's transmitter as an ARP request nothing answers.
ifconfig wz0 inet 10.77.0.1 netmask 255.255.255.0
ifconfig wz1 inet 10.77.1.1 netmask 255.255.255.0
ifconfig wz2 inet 10.77.2.1 netmask 255.255.255.0
ifconfig wz1
ifconfig wz2
ping 10.77.0.1 1
ping 10.77.1.1 1
ping 10.77.2.1 1
ping 10.77.1.2 1
