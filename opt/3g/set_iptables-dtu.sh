####!/bin/bash
wan_if=eth0
ap_if=wlan0
ap_if1=eth0:0
RES=`ifconfig | grep ppp0|grep -v grep | wc -l`
if [ "$RES" -ge "1" ]
then
	wan_if=ppp0
fi
if [ $1 == "eth0" ]
then 
	wan_if=eth0
elif [ $1 == "ppp0" ]
then 
	wan_if=ppp0
elif [ $1 == "wlan0" ]
then
    wan_if=wlan0
fi
echo 1 > /proc/sys/net/ipv4/ip_forward
#echo 1 > /proc/sys/net/ipv4/conf/$wan_if/proxy_arp
iptables -t filter -D FORWARD -i $ap_if -p tcp -m state --state INVALID -j DROP
iptables -t filter -A FORWARD -i $ap_if -p tcp -m state --state INVALID -j DROP
iptables -t filter -D FORWARD -i $ap_if1 -p tcp -m state --state INVALID -j DROP
iptables -t filter -A FORWARD -i $ap_if1 -p tcp -m state --state INVALID -j DROP
iptables -t nat -D POSTROUTING 1
iptables -t nat -A POSTROUTING -o $wan_if -j MASQUERADE
if [ $wan_if == "ppp0" ]||[ $wan_if == "wlan0" ]||[ $wan_if == "eth0" ]
then 
	ifconfig eth0:0 192.168.101.100
	killall dhcpd
	sleep 1
	/opt/rt3070/ap/dhcpd &
fi
